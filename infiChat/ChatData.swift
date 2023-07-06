//
//  ChatData.swift
//  infiChat
//
//  Created by Walter on 2023/6/21.
//
import CoreData
import Foundation
import OpenAI

@MainActor
public final class ChatDataController: ObservableObject {
    let viewContext: NSManagedObjectContext
    let container: NSPersistentContainer
    @Published var messages: [Message]
    @Published var prompts: [Prompt]
    @Published var isResponding = false
    @Published var typingMessage = ""
    @Published var respondingMessage: Message?
    @Published var respondError: String?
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
        messages = fetchStoredMessages()
        prompts = fetchStoredPrompts()
    }

    private func fetchStoredMessages() -> [Message] {
        let fetchRequest: NSFetchRequest<Message> = Message.fetchRequest()
        let messageStartFrom = UserDefaults.standard.messageStartFrom

        let sortDescriptor = NSSortDescriptor(key: "created", ascending: true)
        fetchRequest.predicate = NSPredicate(format: "created > %@", messageStartFrom! as NSDate)
        fetchRequest.sortDescriptors = [sortDescriptor]
        do {
            let results = try viewContext.fetch(fetchRequest)
            return results
        } catch {
            print("Failed to fetch stored messages:", error)
            return []
        }
    }

    private func fetchStoredPrompts() -> [Prompt] {
        let fetchRequest: NSFetchRequest<Prompt> = Prompt.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "name", ascending: true)
        fetchRequest.sortDescriptors = [sortDescriptor]
        do {
            let results = try viewContext.fetch(fetchRequest)
            return results
        } catch {
            print("Failed to fetch stored messages:", error)
            return []
        }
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

    private func initializeQuery() -> ChatQuery {
        let contextMessageCount = 3
        let lastMessage = messages.last
        var contextMessages = messages.suffix(contextMessageCount).map { message in
            Chat(role: Chat.Role(rawValue: message.role!) ?? .user, content: message.content!)
        }
        if let promptContent = lastMessage?.prompt?.content, !promptContent.isEmpty {
            let systemMessage = Chat(role: .system, content: promptContent)
            let userMessage = Chat(role: .user, content: lastMessage?.content)
            switch promptMode {
            case .userInputWithSystemMessage:
                contextMessages = [systemMessage, userMessage]
            case .userInputWithSystemMessageAndContext:
                contextMessages.insert(systemMessage, at: 0)
            case .userInputOnly:
                break
            }
        }
        print("lastMessage\n", messages.last as Any, "\n contextMessages\n", contextMessages)

        return ChatQuery(model: .gpt3_5Turbo_16k, messages: contextMessages)
    }

    private func requestChatStream() async {
        let apiToken = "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"
        let openAI = OpenAI(apiToken: apiToken)
        let query = initializeQuery()
        respondingMessage = createMessage(role: "assistant")
        messages.append(respondingMessage!)
        isResponding = true
        typingMessage = ""
        respondError = ""

        do {
            for try await result in openAI.chatsStream(query: query) {
                guard isResponding else { return }
                let lastMessageIndex = messages.count - 1
                for choice in result.choices {
                    let updatedContent = (respondingMessage?.content ?? "") + (choice.delta.content ?? "")
                    respondingMessage?.externalId = result.id
                    respondingMessage?.created = Date(timeIntervalSince1970: TimeInterval(result.created))
                    respondingMessage?.content = updatedContent
                    messages[lastMessageIndex] = respondingMessage!

                    if choice.finishReason != nil {
                        isResponding = false
                        if viewContext.hasChanges {
                            try? viewContext.save()
                        }
                    }
                }
            }

        } catch {
            isResponding = false
            respondError = error.localizedDescription
        }
    }

    private func createMessage(content: String? = "", role: String, prompt: Prompt? = nil) -> Message {
        let message = Message(context: viewContext)
        message.id = UUID()
        message.content = content
        message.role = role
        message.created = Date()
        message.externalId = ""
        message.prompt = prompt
        return message
    }

    private func removeMessages(from message: Message) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == message.id }), messageIndex < messages.count else { return }
        deleteStoredMessages(from: message)
        messages.removeSubrange(messageIndex ..< messages.count)
    }

    func fetchChatResult(_ messageContent: String?, _ prompt: Prompt?) async {
        guard messageContent != nil else { return }
        let userMessage = createMessage(content: messageContent, role: "user", prompt: prompt)
        messages.append(userMessage)
        await requestChatStream()
    }

    func regenerateAssitantMessage(_ message: Message) async {
        removeMessages(from: message)
        await requestChatStream()
    }

    func rewriteUserMessage(_ message: Message) {
        removeMessages(from: message)
        typingMessage = message.content ?? ""
    }

    func createNewChat() {
        UserDefaults.standard.messageStartFrom = Date()
        messages = []
    }
}
