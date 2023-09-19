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
    @Published var typingMessage = ""
    @Published var isResponding = false
    @Published var respondingMessage: Message?
    @Published var respondError: String = ""
    @Published var commands: [Command] = []
    @Published var globalCommand: Command?
    @Published var inlineCommand: Command?
    @Published var filteredCommands: [Command] = []
    @Published var uniSheetView: AnyView? = nil
    @Published var showCommandPanel = false
    @Published var pasteboardText = ""

    init() {
        setConversation()
        commands = store.fetchStoredCommands()
        setHotkeyObverver()
    }

    private func setHotkeyObverver() {
        #if os(macOS)
            KeyboardShortcuts.onKeyDown(for: .activeApp, action: { [self] in
                NSApplication.shared.activate(ignoringOtherApps: true)
                let pasteBoard = NSPasteboard.general
                if UserDefaults.standard.textFromClipboard, let clipboardString = pasteBoard.string(forType: .string) {
                    self.pasteboardText = clipboardString
                }
            })
        #endif
    }

    func setConversation(_ conversationId: UUID? = nil) {
        stopGenerating()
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
        globalCommand = conversation?.command
    }

    func createNewConversation(command: Command? = nil) {
        conversation = store.newConversation(command: command)
        UserDefaults.standard.conversationId = conversation?.id
        setConversation(conversation?.id)
    }

    func updateGlobalCommand(_ command: Command?) {
        guard messages.isEmpty else {
            return
        }
        globalCommand = command
        conversation?.command = command
        store.contextSave()
    }

    func startGenerating(message: String? = nil, command: String? = nil) {
        guard !UserDefaults.standard.apiToken.isEmpty else {
            showSettingsSheet()
            return
        }
        var message = message != nil ? message : typingMessage
        let command = command != nil ? command : inlineCommand?.content

        if !pasteboardText.isEmpty {
            message = "\"\(pasteboardText)\"\n\(message ?? "")"
        }

        if let message = message,!message.isEmpty,!isResponding {
            let userMessage = store.newMessage(content: message, role: "user", conversation: conversation)
            messages.append(userMessage)
            Task {
                await fetchChatResult(messageContent: message, commandContent: command)
            }
        }
    }

    func stopGenerating() {
        Task {
            await MainActor.run {
                isResponding = false
            }
        }
        setSelectedCommand(nil)
    }

    @MainActor
    func regenerateAssitantMessage(_ message: Message) async {
        removeMessages(from: message)
        if let userMessage = messages.last?.content {
            inlineCommand = commands.first { userMessage.contains("/\($0.name ?? "") ") }
            await fetchChatResult(messageContent: userMessage)
        }
    }

    private func removeMessages(from message: Message) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == message.id }), messageIndex < messages.count else { return }
        messages.removeSubrange(messageIndex ..< messages.count)
        store.deleteStoredMessages(from: message)
    }

    @MainActor
    func fetchChatResult(messageContent: String?, commandContent: String? = nil) async {
        guard var messageContent = messageContent else { return }

        let apiToken = UserDefaults.standard.apiToken
        let gptModel = UserDefaults.standard.gptModel
        let contextSize = UserDefaults.standard.contextSize

        let openAI = OpenAI(apiToken: apiToken)

        let defaultSystemMessage = "You are infiChat, a helpful assistant."

        var contextMessages = messages.suffix(contextSize).map { message in
            Chat(role: Chat.Role(rawValue: message.role!) ?? .user, content: message.content!)
        }

        var systemMessageContent: String?
        if let commandContent = commandContent {
            systemMessageContent = commandContent
        } else if let selectedCommand = inlineCommand {
            systemMessageContent = selectedCommand.content
        } else if let command = conversation?.command {
            systemMessageContent = command.content
        } else {
            systemMessageContent = defaultSystemMessage
        }

        if var systemMessageContent = systemMessageContent {
            let outputLanguage = UserDefaults.standard.outputLanguage
            if outputLanguage != "None" {
                systemMessageContent = "\(systemMessageContent)\n\n(Please anser in \(outputLanguage))"
            }
            let systemMessage = Chat(role: .system, content: systemMessageContent)

            if let command = inlineCommand {
                messageContent = messageContent.replacingOccurrences(of: "/\(command.name ?? "") ", with: "")
                let userMessage = Chat(role: .user, content: messageContent)
                contextMessages = [systemMessage, userMessage]
            } else {
                contextMessages.insert(systemMessage, at: 0)
            }
        }

        let query = ChatQuery(model: gptModel, messages: contextMessages)

        Task {
            await MainActor.run {
                isResponding = true
                typingMessage = ""
                pasteboardText = ""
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
                            stopGenerating()
                            store.contextSave()
                        }
                    }
                }
            }
        } catch {
            stopGenerating()
            respondError = error.localizedDescription
        }
    }

    func rewriteUserMessage(_ message: Message) {
        removeMessages(from: message)
        typingMessage = message.content ?? ""
    }

    func setSelectedCommand(_ command: Command? = nil, isNewChat: Bool = false) {
        withAnimation {
            if let command = command {
                if isNewChat {
                    createNewConversation(command: command)
                    inlineCommand = nil
                    typingMessage = ""
                    impactFeedback()
                } else {
                    inlineCommand = command
                    if let commandName = command.name {
                        typingMessage = "/\(commandName) "
                    } else {
                        typingMessage = ""
                    }
                }
            } else {
                inlineCommand = nil
                typingMessage = ""
            }
            showCommandPanel = false
        }
    }

    func dismissUniSheet() {
        uniSheetView = nil
    }

    func showSettingsSheet() {
        uniSheetView = AnyView(Settings().presentationDetents([.medium, .large]))
    }
}

struct FeaturedCommand: Decodable, Identifiable, Hashable {
    var id: Int
    var icon: String
    var name: String
    var desc: String
    var content: String
    var language: String
    var category: String
}
