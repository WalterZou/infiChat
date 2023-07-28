//
//  AppState.swift
//  infiChat
//
//  Created by Walter on 2023/6/21.
//
import CoreData
import OpenAI
#if os(macOS)
    import AppKit
    import KeyboardShortcuts
#endif

@MainActor
public final class AppState: ObservableObject {
    let viewContext: NSManagedObjectContext
    let container: NSPersistentContainer
    @Published var messages: [Message]
    @Published var conversation: Conversation?
    @Published var prompts: [Prompt]
    @Published var isResponding = false
    @Published var typingMessage = ""
    @Published var respondingMessage: Message?
    @Published var respondError: String?
    @Published var focusedPrompt: Prompt?
    @Published var promptMode: PromptMode = .userInputOnly

    enum PromptMode {
        case userInputOnly
        case userInputWithSystemMessage
        case userInputWithSystemMessageAndContext
    }

    init() {
        viewContext = PersistenceController.preview.container.viewContext
        container = PersistenceController.preview.container
        messages = []
        prompts = []

        initialize()
    }

    private func initialize() {
        setCoversation()
        prompts = fetchStoredPrompts()
        setHotkeyObverver()
    }

    private func setHotkeyObverver() {
        #if os(macOS)
            KeyboardShortcuts.onKeyDown(for: .activeApp, action: {
                NSApplication.shared.activate(ignoringOtherApps: true)
                let pasteBoard = NSPasteboard.general
                if let clipboardString = pasteBoard.string(forType: .string) {
                    self.typingMessage = clipboardString
                    pasteBoard.clearContents()
                }
            })
        #endif
    }

    func setCoversation(_ conversationId: UUID? = nil) {
        if let conversationId = conversationId {
            conversation = fetchStoredConversationById(conversationId)
        } else if let conversationId = UserDefaults.standard.conversationId {
            conversation = fetchStoredConversationById(conversationId)
        } else {
            conversation = fetchStoredConversations(1).first
        }

        if conversation == nil {
            createNewConversation()
        }

        let conversationMessages = conversation?.messages?.allObjects as? [Message] ?? []
        messages = conversationMessages.sorted(by: { ($0.created ?? Date.distantPast) < ($1.created ?? Date.distantPast) })
    }

    func fetchStoredConversations(_ limit: Int? = nil) -> [Conversation] {
        let fetchRequest: NSFetchRequest<Conversation> = Conversation.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "created", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        if let limit = limit { fetchRequest.fetchLimit = limit }
        do {
            let results = try viewContext.fetch(fetchRequest)
            return results
        } catch {
            print("Failed to fetch stored messages:", error)
            return []
        }
    }

    private func fetchStoredConversationById(_ conversationId: UUID) -> Conversation? {
        let fetchRequest: NSFetchRequest<Conversation> = Conversation.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "created", ascending: true)
        fetchRequest.predicate = NSPredicate(format: "id = %@", conversationId as CVarArg)
        fetchRequest.sortDescriptors = [sortDescriptor]
        do {
            let results = try viewContext.fetch(fetchRequest)
            return results.first
        } catch {
            print("Failed to fetch stored conversation:", error)
            return nil
        }
    }

    func fetchStoredPrompts() -> [Prompt] {
        let fetchRequest: NSFetchRequest<Prompt> = Prompt.fetchRequest()
        var results: [Prompt] = []

        do {
            results = try viewContext.fetch(fetchRequest)
        } catch {
            print("Failed to fetch stored prompts:", error)
            return []
        }

        let promptsOrder = UserDefaults.standard.promptsOrder
        if !promptsOrder.isEmpty {
            results.sort { prompt1, prompt2 -> Bool in
                if let index1 = promptsOrder.firstIndex(where: { $0 == prompt1.id }),
                   let index2 = promptsOrder.firstIndex(where: { $0 == prompt2.id })
                {
                    return index1 < index2
                } else {
                    return false
                }
            }
        }
        return results
    }

    private func deleteStoredMessages(from message: Message) {
        let viewContext = container.newBackgroundContext()
        let fetchRequest: NSFetchRequest<Message> = Message.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "created >= %@", message.created! as NSDate)

        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest as! NSFetchRequest<NSFetchRequestResult>)

        do {
            try viewContext.execute(deleteRequest)
            try viewContext.save()
        } catch {
            print("Failed to delete stored messages: \(error)")
        }
    }

    @MainActor
    func fetchChatResult(_ messageContent: String?, _ prompt: Prompt?) async {
        guard messageContent != nil else { return }
        let userMessage = newMessage(content: messageContent, role: "user", prompt: prompt)
        messages.append(userMessage)

        await requestChatStream()
    }

    @MainActor
    private func requestChatStream() async {
        let apiToken = UserDefaults.standard.apiToken
        let openAI = OpenAI(apiToken: apiToken)
        let query = initializeQuery()

        Task {
            await MainActor.run {
                respondingMessage = newMessage(role: "assistant")
                typingMessage = ""
                respondError = ""
                isResponding = true
                messages.append(respondingMessage!)
            }
        }

        do {
            for try await result in openAI.chatsStream(query: query) {
                guard isResponding else { return }
                if let index = messages.firstIndex(where: { $0.id == respondingMessage?.id }) {
                    for choice in result.choices {
                        let updatedContent = (respondingMessage?.content ?? "") + (choice.delta.content ?? "")

                        respondingMessage?.externalId = result.id
                        respondingMessage?.created = Date(timeIntervalSince1970: TimeInterval(result.created))
                        respondingMessage?.content = updatedContent
                        messages[index] = respondingMessage!
                        // 手机震动反馈，仅 iOS 下有效
                        impactFeedback()

                        if choice.finishReason != nil {
                            isResponding = false

                            if viewContext.hasChanges {
                                try? viewContext.save()
                            }
                        }
                    }
                }
            }

        } catch {
            isResponding = false
            respondError = error.localizedDescription
        }
    }

    private func initializeQuery() -> ChatQuery {
        let contextMessageCount = UserDefaults.standard.contextMessageCount
        let gptModel = UserDefaults.standard.gptModel
        let lastMessage = messages.last
        var contextMessages = messages.suffix(contextMessageCount).map { message in
            Chat(role: Chat.Role(rawValue: message.role!) ?? .user, content: message.content!)
        }
        if let promptContent = messages.last?.prompt?.content, !promptContent.isEmpty {
            let systemMessage = Chat(role: .system, content: promptContent)
            let userMessage = Chat(role: .user, content: lastMessage?.content)
            if focusedPrompt != nil {
                contextMessages.insert(systemMessage, at: 0)
            } else {
                contextMessages = [systemMessage, userMessage]
            }
        }
        return ChatQuery(model: gptModel, messages: contextMessages)
    }

    func newConversation() -> Conversation {
        let conversation = Conversation(context: viewContext)
        conversation.id = UUID()
        conversation.created = Date()
        return conversation
    }

    private func newMessage(content: String? = "", role: String, prompt: Prompt? = nil) -> Message {
        let message = Message(context: viewContext)
        message.id = UUID()
        message.content = content
        message.role = role
        message.created = Date()
        message.externalId = ""
        message.prompt = prompt
        message.conversation = conversation
        return message
    }

    private func removeMessages(from message: Message) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == message.id }), messageIndex < messages.count else { return }
        deleteStoredMessages(from: message)
        messages.removeSubrange(messageIndex ..< messages.count)
    }

    @MainActor
    func regenerateAssitantMessage(_ message: Message) async {
        removeMessages(from: message)
        await requestChatStream()
    }

    func rewriteUserMessage(_ message: Message) {
        removeMessages(from: message)
        typingMessage = message.content ?? ""
    }

    func createNewConversation() {
        guard let messagesCount = conversation?.messages?.count, messagesCount > 0 else { return }
        conversation = newConversation()
        messages.removeAll()

        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                // Handle the error appropriately
            }
        }
    }

    func deleteConversation(_ conversationId: UUID) {
        let fetchRequest: NSFetchRequest<Conversation> = Conversation.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id = %@", conversationId as CVarArg)

        do {
            let results = try viewContext.fetch(fetchRequest)
            if let conversation = results.first {
                viewContext.delete(conversation)
                try viewContext.save()
            }
        } catch {
            print("Failed to delete conversation:", error)
        }
    }
}
