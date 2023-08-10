//
//  Persistence.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        let conversation = Conversation(context: viewContext)
        conversation.id = UUID()
        conversation.created = Date()
//        // 添加 Message 测试数据
        let userMessage = Message(context: viewContext)
        userMessage.id = UUID()
        userMessage.content = "Swift UI"
        userMessage.role = "user"
        userMessage.created = Date()
        let assistantMessage = Message(context: viewContext)
        assistantMessage.id = UUID()
        assistantMessage.content = "SwiftUI帮助您使用Swift的强大功能，在所有Apple平台上构建出色的应用程序，而只需编写相对较少的代码。您可以使用同一套工具和API，为任何Apple设备上的所有用户带来更好的体验。"
        assistantMessage.role = "assistant"
        assistantMessage.created = Date()
        // 添加 Prompts 测试数据

        [
            ["DA4BA7AB-60DA-40BA-8ABA-9B6897795409", "翻译", "请将下面内容进行翻译位中文"],
            ["774F1D4B-2E8B-4CAE-84F4-B5396DD5D1F2", "总结", "请用中文总结下面内容"],
            ["E0D0A7D8-88A7-464A-8B1D-EDC96DE1EE5C", "Swift", "你是一个 Swift 开发大师，请用中文回答下面关于 Swift 开发相关的问题"],
            ["F6EE03C5-3CFB-4DDE-BAA6-034D6D53B4DE", "小红书", "请将下面的内容用小红书风格的风格改写"]
        ].forEach { item in
            let prompt = Prompt(context: viewContext)
            prompt.id = UUID(uuidString: item[0])
            prompt.content = item[2]
            prompt.name = item[1]
        }

        conversation.addToMessages(userMessage)
        conversation.addToMessages(assistantMessage)

        do {
            try viewContext.save()
        } catch {
            // Replace this implementation with code to handle the error appropriately.
            // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentCloudKitContainer

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "infiChat")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { _, error in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.

                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    // 保存数据变化
    func contextSave() {
        let viewContext = container.viewContext
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                print("Failed to save data: \(error)")
            }
        }
    }

    // 创建新的会话
    func newConversation() -> Conversation {
        let viewContext = container.viewContext
        let conversation = Conversation(context: viewContext)
        conversation.id = UUID()
        conversation.created = Date()
        contextSave()
        return conversation
    }

    // 获取会话（历史）列表
    func fetchStoredConversations(_ limit: Int? = nil) -> [Conversation] {
        let viewContext = container.viewContext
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

    // 获取指定的会话
    func fetchStoredConversationById(_ conversationId: UUID) -> Conversation? {
        let viewContext = container.viewContext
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

    // 删除指定的会话
    func deleteConversation(_ conversationId: UUID) {
        let viewContext = container.viewContext
        let fetchRequest: NSFetchRequest<Conversation> = Conversation.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id = %@", conversationId as CVarArg)

        do {
            let results = try viewContext.fetch(fetchRequest)
            if let conversation = results.first {
                viewContext.delete(conversation)
                contextSave()
            }
        } catch {
            print("Failed to delete conversation:", error)
        }
    }

//
    func newPrompt(name: String, content: String, icon: String) -> Prompt {
        let viewContext = container.viewContext
        let newPrompt = Prompt(context: viewContext)
        newPrompt.id = UUID()
        newPrompt.name = name
        newPrompt.content = content
        newPrompt.icon = icon
        contextSave()
        return newPrompt
    }

    // 获取 Prompts 并根据用户自定义顺序排序
    func fetchStoredPrompts() -> [Prompt] {
        let viewContext = container.viewContext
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

    // 删除指定的Prompt
    func deletePrompt(_ promptId: UUID) {
        let viewContext = container.viewContext
        let fetchRequest: NSFetchRequest<Prompt> = Prompt.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id = %@", promptId as CVarArg)

        do {
            let results = try viewContext.fetch(fetchRequest)
            if let conversation = results.first {
                viewContext.delete(conversation)
                contextSave()
            }
        } catch {
            print("Failed to delete prompt:", error)
        }
    }

//
    // 创建新的 Message
    func newMessage(content: String? = "", role: String, prompt: Prompt? = nil, conversation: Conversation? = nil) -> Message {
        let viewContext = container.viewContext
        let message = Message(context: viewContext)
        message.id = UUID()
        message.content = content
        message.role = role
        message.created = Date()
        message.externalId = ""
        message.prompt = prompt
        message.conversation = conversation
        contextSave()
        return message
    }

    // 删除单条（指定） Message
    func deleteStoredMessages(from message: Message) {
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
}
