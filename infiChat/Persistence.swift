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

//        // 添加 Message 测试数据
        let userMessage = Message(context: viewContext)
        userMessage.id = UUID()
        userMessage.content = "标题和SKU名字不符合，这种是什么情况导致的呀？"
        userMessage.role = "user"
        userMessage.created = Date()
        let assistantMessage = Message(context: viewContext)
        assistantMessage.id = UUID()
        assistantMessage.content = "请注意，这只是一个示例，您可以根据您的需求自定义测试数据。另外，如果您的应用程序中有很多数据，您可能需要编写一些辅助方法来生成测试数据，以便在预览中使用。"
        assistantMessage.role = "assistant"
        assistantMessage.created = Date()
        // 添加 Prompts 测试数据

        [
            ["翻译", "请将下面内容进行翻译位中文"],
            ["总结", "请用中文总结下面内容"],
            ["Swift", "请回答下面关于 Swift 开发相关的问题"],
            ["小红书", "请将下面的内容用小红书风格的风格改写"]
        ].forEach { item in
            let prompt = Prompt(context: viewContext)
            prompt.id = UUID()
            prompt.content = item[1]
            prompt.name = item[0]
        }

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
}
