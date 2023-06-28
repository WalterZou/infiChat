//
//  ChatData.swift
//  infiChat
//
//  Created by Walter on 2023/6/21.
//
import CoreData
import Foundation
import OpenAI
import SwiftUI

extension UserDefaults {
    enum UserDefaultsKeys: String {
        case apiToken
        case messageStartFrom
        case contextMessageCount
    }

    // 使用泛型避免代码重复
    func getValue<T>(forKey key: UserDefaultsKeys) -> T? {
        return object(forKey: key.rawValue) as? T
    }

    // 使用泛型避免代码重复
    func setValue<T>(_ value: T?, forKey key: UserDefaultsKeys) {
        set(value, forKey: key.rawValue)
    }

    // 重构后的apiToken属性
    var apiToken: String {
        get {
            return getValue(forKey: .apiToken) ?? ""
        }
        set {
            setValue(newValue, forKey: .apiToken)
        }
    }

    // 重构后的messageStartFrom属性
    var messageStartFrom: Date? {
        get {
            return getValue(forKey: .messageStartFrom) ?? Date(timeIntervalSince1970: 0)
        }
        set {
            setValue(newValue, forKey: .messageStartFrom)
        }
    }

    // 重构后的contextMessageCount属性
    var contextMessageCount: Int {
        get {
            return getValue(forKey: .contextMessageCount) ?? 0
        }
        set {
            setValue(newValue, forKey: .contextMessageCount)
        }
    }
}

public final class ChatDataController: ObservableObject {
    let viewContext: NSManagedObjectContext
    @Published var messages: [Message]
    @Published var prompts: [Prompt]
    @Published var isResponding = false
    @Published var typingMessage = ""
    @Published var respondingMessage = ""
    @Published var errorMessage = ""

    init() {
        self.viewContext = PersistenceController.preview.container.viewContext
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
        resultMessage.id = UUID()
        resultMessage.content = ""
        resultMessage.role = "assistant"
        resultMessage.created = Date()
        resultMessage.externalId = ""
        resultMessage.prompt = nil

        isResponding = true // 开启获取回答响应中状态

        openAI.chatsStream(query: query) { partialResult in
            switch partialResult {
            case .success(let result):
                for choice in result.choices {
                    self.respondingMessage = self.respondingMessage + (choice.delta.content ?? "")
                    if result.id == resultMessage.externalId {
                        resultMessage.content = (resultMessage.content ?? "") + (choice.delta.content ?? "")
                    } else {
                        resultMessage.externalId = result.id
                        resultMessage.created = Date(timeIntervalSince1970: result.created)
                        self.messages.append(resultMessage)
                    }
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
                try self.viewContext.save()
            } catch {
                print("Failed to save result messages: \(error)")
            }
            print("Completion", self.isResponding)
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
