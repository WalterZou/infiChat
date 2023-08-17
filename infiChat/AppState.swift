//
//  AppState.swift
//  infiChat
//
//  Created by Walter on 2023/6/21.
//
import CoreData
import OpenAI
import SwiftUI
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
    @Published var commands: [Command] = []
    @Published var filteredCommands: [Command] = []
    @Published var isResponding = false
    @Published var typingMessage = ""
    @Published var respondingMessage: Message?
    @Published var respondError: String = ""
    @Published var selectedCommand: Command?
    @Published var commandMode: CommandMode = .contextless
    @Published var uniSheetView: AnyView? = nil

    init() {
        setCoversation()
        commands = store.fetchStoredCommands()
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
    func fetchChatResult(_ messageContent: String?, _ command: Command?) async {
        guard messageContent != nil else { return }
        let userMessage = store.newMessage(content: messageContent, role: "user", command: command, conversation: conversation)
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
                isResponding = true
                typingMessage = ""
                respondError = ""
                respondingMessage = store.newMessage(role: "assistant", conversation: conversation!)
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
        if let commandContent = selectedCommand?.content, !commandContent.isEmpty {
            let systemMessage = Chat(role: .system, content: commandContent)
            let userMessage = Chat(role: .user, content: lastMessage?.content)
            if commandMode == .contextual {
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

    func startGenerating(_ command: Command? = nil) {
        var canSubmit: Bool {
            let trimmedMessage = typingMessage.trimmingCharacters(in: .whitespacesAndNewlines)
            return !isResponding && !trimmedMessage.isEmpty && trimmedMessage != "/"
        }
        guard canSubmit else { return }
        Task {
            await fetchChatResult(typingMessage, command)
        }
    }

    func stopGenerating() {
        Task {
            await MainActor.run {
                isResponding = false
            }
        }
    }

    func setSelectedCommand(_ command: Command? = nil, mode: CommandMode = .contextless) {
        withAnimation {
            if let command = command {
                selectedCommand = command
                commandMode = mode
            } else {
                selectedCommand = nil
            }
            typingMessage = ""
            filteredCommands.removeAll()
        }
    }

    func toggleCommandMode() {
        if commandMode == .contextless {
            commandMode = .contextual
            createNewConversation()
        } else {
            commandMode = .contextless
        }
        impactFeedback()
    }

    func dismissUniSheet() {
        uniSheetView = nil
    }
}
