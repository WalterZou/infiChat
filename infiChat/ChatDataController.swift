//
//  ChatDataController.swift
//  infiChat
//
//  Created by Walter on 2023/6/20.
//

import CoreData
import Foundation
import OpenAI
import SwiftUI

public final class ChatData: ObservableObject {
    @Environment(\.managedObjectContext) private var viewContext

    @Published private(set) var messages: [Message] = []
    @Published private(set) var prompts: [Prompt] = []

    init(startFrom: Date? = nil) {
        messages = fetchMessages(startFrom: startFrom)
        prompts = fetchPrompts()
    }

    private func fetchMessages(startFrom: Date?) -> [Message] {
        let fetchRequest: NSFetchRequest<Message> = Message.fetchRequest()

        if let startFrom = startFrom {
            fetchRequest.predicate = NSPredicate(format: "created >= %@", startFrom as NSDate)
        }

        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Message.created, ascending: true)]

        do {
            let result = try viewContext.fetch(fetchRequest)
            return result
        } catch {
            print("Error fetching messages: \(error)")
            return []
        }
    }

    private func fetchPrompts() -> [Prompt] {
        let fetchRequest: NSFetchRequest<Prompt> = Prompt.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Prompt.name, ascending: true)]
        do {
            let result = try viewContext.fetch(fetchRequest)
            return result
        } catch {
            print("Error fetching prompts: \(error)")
            return []
        }
    }

    func fetchChatResult(_ messageContent: String, prompt: String?) {
        let apiToken = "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"
        let openAI = OpenAI(apiToken: apiToken)
        let contextMessageCount = 3
        var contextMessages = messages.suffix(contextMessageCount).map { message in
            Chat(role: Chat.Role(rawValue: message.role!) ?? .user, content: message.content!)
        }
        contextMessages.append(Chat(role: .user, content: messageContent))
        let chatQuery = ChatQuery(model: "gpt-3.5-turbo-0601", messages: contextMessages)
        openAI.chats(query: chatQuery, completion: { result in
            print("ChatStreamResult", result)
        })

        // Use the `openAI` instance for further operations
    }
}
