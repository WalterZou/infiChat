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

    // 从本地 JSON 文件加载 Commands 并存储到 CoreData（仅执行一次）
    func loadCommandLibrary() {
        let latestVersion = "1.0.1"
        let currentVersion = UserDefaults.standard.commandStoreVersion
        guard currentVersion != latestVersion else { return }

        var commands: [FeaturedCommand] = []
        let pathString = Bundle.main.path(forResource: "CommandStore", ofType: "json")
        if let path = pathString {
            let url = URL(fileURLWithPath: path)

            do {
                let data = try Data(contentsOf: url)

                let decoder = JSONDecoder()

                DispatchQueue.main.async {
                    do {
                        commands = try decoder.decode([FeaturedCommand].self, from: data)
                        for command in commands {
                            newCommand(name: command.name, prompt: command.prompt, icon: command.icon)
                        }
                        UserDefaults.standard.commandStoreVersion = latestVersion

                    } catch {
                        print("Decode Json Error")
                    }
                }
            } catch {
                print("Parse Data Error")
            }
        }
    }

    // 创建新的 Command
    func newCommand(name: String, prompt: String, icon: String) -> Command {
        let viewContext = container.viewContext
        let newCommand = Command(context: viewContext)
        newCommand.id = UUID()
        newCommand.name = name
        newCommand.prompt = prompt
        newCommand.icon = icon
//        contextSave()
        return newCommand
    }

    // 获取 Commands 并根据用户自定义顺序排序
    func fetchStoredCommands() -> [Command] {
        let viewContext = container.viewContext
        let fetchRequest: NSFetchRequest<Command> = Command.fetchRequest()
        var results: [Command] = []

        do {
            results = try viewContext.fetch(fetchRequest)
        } catch {
            print("Failed to fetch stored commands:", error)
            return []
        }

        let commandsOrder = UserDefaults.standard.commandsOrder
        if !commandsOrder.isEmpty {
            results.sort { command1, command2 -> Bool in
                if let index1 = commandsOrder.firstIndex(where: { $0 == command1.id }),
                   let index2 = commandsOrder.firstIndex(where: { $0 == command2.id })
                {
                    return index1 < index2
                } else {
                    return false
                }
            }
        }
        return results
    }

    // 删除指定的Command
    func deleteCommand(_ commandId: UUID) {
        let viewContext = container.viewContext
        let fetchRequest: NSFetchRequest<Command> = Command.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id = %@", commandId as CVarArg)

        do {
            let results = try viewContext.fetch(fetchRequest)
            if let conversation = results.first {
                viewContext.delete(conversation)
                contextSave()
            }
        } catch {
            print("Failed to delete command:", error)
        }
    }

//
    // 创建新的 Message
    func newMessage(content: String? = "", role: String, command: Command? = nil, conversation: Conversation? = nil) -> Message {
        let viewContext = container.viewContext
        let message = Message(context: viewContext)
        message.id = UUID()
        message.content = content
        message.role = role
        message.created = Date()
        message.externalId = ""
        message.command = command
        message.conversation = conversation
//        contextSave()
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
