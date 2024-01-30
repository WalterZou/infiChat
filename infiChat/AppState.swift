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
    @Published var agents: [Agent] = []
    @Published var globalAgent: Agent?
    @Published var inlineAgent: Agent?
    @Published var filteredAgents: [Agent] = []
    @Published var uniSheetView: AnyView? = nil
    @Published var showAgentPanel = false
    @Published var pasteboardText = ""

    init() {
        setConversation()
        agents = store.fetchStoredAgents()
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
        globalAgent = conversation?.agent
    }

    func createNewConversation(agent: Agent? = nil) {
        conversation = store.newConversation(agent: agent)
        UserDefaults.standard.conversationId = conversation?.id
        setConversation(conversation?.id)
    }

    func updateGlobalAgent(_ agent: Agent?) {
        guard messages.isEmpty else {
            return
        }
        globalAgent = agent
        conversation?.agent = agent
        store.contextSave()
    }

    func startGenerating(message: String? = nil, agent: String? = nil) {
        guard !UserDefaults.standard.apiToken.isEmpty else {
            showSettingsSheet()
            return
        }
        var message = message != nil ? message : typingMessage
        let agent = agent != nil ? agent : inlineAgent?.content

        if !pasteboardText.isEmpty {
            message = "\"\(pasteboardText)\"\n\(message ?? "")"
        }

        if let message = message,!message.isEmpty,!isResponding {
            let userMessage = store.newMessage(content: message, role: "user", conversation: conversation)
            messages.append(userMessage)
            Task {
                await fetchChatResult(messageContent: message, agentContent: agent)
            }
        }
    }

    func stopGenerating() {
        Task {
            await MainActor.run {
                isResponding = false
            }
        }
        setSelectedAgent(nil)
    }

    @MainActor
    func regenerateAssitantMessage(_ message: Message) async {
        removeMessages(from: message)
        if let userMessage = messages.last?.content {
            inlineAgent = agents.first { userMessage.contains("@\($0.name ?? "") ") }
            await fetchChatResult(messageContent: userMessage)
        }
    }

    private func removeMessages(from message: Message) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == message.id }), messageIndex < messages.count else { return }
        messages.removeSubrange(messageIndex ..< messages.count)
        store.deleteStoredMessages(from: message)
    }

    @MainActor
    func fetchChatResult(messageContent: String?, agentContent: String? = nil) async {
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
        if let agentContent = agentContent {
            systemMessageContent = agentContent
        } else if let selectedAgent = inlineAgent {
            systemMessageContent = selectedAgent.content
        } else if let agent = conversation?.agent {
            systemMessageContent = agent.content
        } else {
            systemMessageContent = defaultSystemMessage
        }

        if var systemMessageContent = systemMessageContent {
            let outputLanguage = UserDefaults.standard.outputLanguage
            if outputLanguage != "None" {
                systemMessageContent = "\(systemMessageContent)\n\n(Please anser in \(outputLanguage))"
            }
            let systemMessage = Chat(role: .system, content: systemMessageContent)

            if let agent = inlineAgent {
                messageContent = messageContent.replacingOccurrences(of: "@\(agent.name ?? "") ", with: "")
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

    func setSelectedAgent(_ agent: Agent? = nil, isNewChat: Bool = false) {
        withAnimation {
            if let agent = agent {
                if isNewChat {
                    createNewConversation(agent: agent)
                    inlineAgent = nil
                    typingMessage = ""
                    impactFeedback()
                } else {
                    inlineAgent = agent
                    if let agentName = agent.name {
                        typingMessage = "@\(agentName) "
                    } else {
                        typingMessage = ""
                    }
                }
            } else {
                inlineAgent = nil
                typingMessage = ""
            }
            showAgentPanel = false
        }
    }

    func dismissUniSheet() {
        uniSheetView = nil
    }

    func showSettingsSheet() {
        uniSheetView = AnyView(Settings().presentationDetents([.medium, .large]))
    }
}

struct FeaturedAgent: Decodable, Identifiable, Hashable {
    var id: Int
    var icon: String
    var name: String
    var desc: String
    var content: String
    var language: String
    var category: String
}
