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
    let store = PersistenceController()
    @Published var messages: [Message] = []
    @Published var conversation: Conversation?
    @Published var conversations: [Conversation] = []
    @Published var prompts: [Prompt] = []
    @Published var filteredPrompts: [Prompt] = []
    @Published var isResponding = false
    @Published var typingMessage = ""
    @Published var respondingMessage: Message?
    @Published var respondError: String?
    @Published var focusedPrompt: Prompt?
    @Published var popupViewName: String?

    init() {
        setCoversation()
        prompts = store.fetchStoredPrompts()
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
            conversation = store.fetchStoredConversationById(conversationId)
            UserDefaults.standard.conversationId = conversationId
        } else if let conversationId = UserDefaults.standard.conversationId {
            conversation = store.fetchStoredConversationById(conversationId)
        }

        if conversation == nil {
            if let firstConversation = store.fetchStoredConversations(1).first {
                conversation = firstConversation
            } else {
                createNewConversation()
            }
        }

        let _messages = conversation?.messages?.allObjects as? [Message] ?? []
        messages = _messages.sorted(by: { ($0.created ?? Date.distantPast) < ($1.created ?? Date.distantPast) })
    }

    @MainActor
    func fetchChatResult(_ messageContent: String?, _ prompt: Prompt?) async {
        guard messageContent != nil else { return }
        let userMessage = store.newMessage(content: messageContent, role: "user", prompt: prompt, conversation: conversation)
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
                respondingMessage = store.newMessage(role: "assistant", conversation: conversation!)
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

                        impactFeedback() // iOS下有效

                        if choice.finishReason != nil {
                            store.contextSave()
                            stopGenerating()
                        }
                    }
                }
            }

        } catch {
            stopGenerating()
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

    private func removeMessages(from message: Message) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == message.id }), messageIndex < messages.count else { return }
        messages.removeSubrange(messageIndex ..< messages.count)
        store.deleteStoredMessages(from: message)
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
        if let messagesCount = conversation?.messages?.count, messagesCount == 0 { return }
        conversation = store.newConversation()
        UserDefaults.standard.conversationId = conversation?.id
        setCoversation(conversation?.id)
    }

    func startGenerateing(_ prompt: Prompt? = nil) {
        guard !isResponding else { return }
        guard !typingMessage.isEmpty else { return }
        Task {
            await fetchChatResult(typingMessage, prompt)
        }
    }

    func stopGenerating() {
        Task {
            await MainActor.run {
                isResponding = false
            }
        }
    }

    func togglePromptMode(_ prompt: Prompt? = nil) {
        focusedPrompt = prompt
        if prompt != nil {
            createNewConversation()
        }
        impactFeedback()
    }

    func tooglePopupView(_ viewName: String? = nil) {
        popupViewName = viewName
    }
}
