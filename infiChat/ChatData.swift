//
//  ChatData.swift
//  infiChat
//
//  Created by Walter on 2023/6/21.
//
import CoreData
import Foundation
import OpenAI

public final class ChatDataController: ObservableObject {
    let viewContext: NSManagedObjectContext
    let container: NSPersistentContainer
    @Published var messages: [Message]
    @Published var prompts: [Prompt]
    @Published var isResponding = false
    @Published var typingMessage = ""
    @Published var respondingMessage = ""
    @Published var errorMessage = ""
    @Published var respondingMessageId = UUID()

    init() {
        self.viewContext = PersistenceController.preview.container.viewContext
        self.container = PersistenceController.preview.container
        self.messages = []
        self.prompts = []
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

    private func requestChatStream() {
        let apiToken = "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"
        let openAI = OpenAI(apiToken: apiToken)
        let contextMessageCount = 3
        let latestMessage = messages.last

        var contextMessages = messages.suffix(contextMessageCount + 1).map { message in
            Chat(role: Chat.Role(rawValue: message.role!) ?? .user, content: message.content!)
        }

        if let promptContent = latestMessage?.prompt?.content, !promptContent.isEmpty {
            let systemMessage = Chat(role: .system, content: promptContent)
            contextMessages.insert(systemMessage, at: 0)
        }

        let query = ChatQuery(model: .gpt3_5Turbo_16k, messages: contextMessages)

        let resultMessage = Message(context: viewContext)
        respondingMessageId = UUID()
        resultMessage.id = respondingMessageId
        resultMessage.content = ""
        resultMessage.role = "assistant"
        resultMessage.created = Date()
        resultMessage.externalId = ""
        resultMessage.prompt = nil
        messages.append(resultMessage)

        isResponding = true // 开启获取回答响应中状态

        openAI.chatsStream(query: query) { [self] partialResult in
            switch partialResult {
            case .success(let result):
                resultMessage.externalId = result.id
                for choice in result.choices {
                    let content = (resultMessage.content ?? "") + (choice.delta.content ?? "")
                    resultMessage.content = content
                    self.respondingMessage = resultMessage.content ?? ""
                    print(resultMessage)
                }
            case .failure:
                self.respondingMessage = ""
                self.isResponding = false
                self.errorMessage = "ChatSteam Interupted"
            }
        } completion: { _ in
            self.respondingMessage = ""
            self.isResponding = false
            do {
                if self.viewContext.hasChanges {
                    try self.viewContext.save()
                }
            } catch {
                print("Failed to save result messages: \(error)")
            }
        }
    }

    private func removeMessages(from message: Message) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == message.id }), messageIndex < messages.count else { return }
        deleteStoredMessages(from: message)
        messages.removeSubrange(messageIndex ..< messages.count)
    }

    func fetchChatResult(_ messageContent: String?, prompt: Prompt?) {
        if let messageContent = messageContent {
            let userMessage = Message(context: viewContext)
            userMessage.id = UUID()
            userMessage.content = messageContent
            userMessage.role = "user"
            userMessage.created = Date()
            userMessage.externalId = ""
            userMessage.prompt = prompt
            messages.append(userMessage)
        }

        requestChatStream()
    }

    func regenerateAssitantMessage(_ message: Message) {
        removeMessages(from: message)
        requestChatStream()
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
