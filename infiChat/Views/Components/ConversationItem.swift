//
//  ConversationItem.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct ConversationItem: View {
    @State var conversation: Conversation
    var title: String
    var content: String
    var created: String
    var count: Int
    init(conversation: Conversation) {
        self.conversation = conversation
        var messages = conversation.messages?.allObjects as? [Message] ?? []
        messages.sort(by: { $0.created! < $1.created! })
        count = messages.filter { $0.content?.isEmpty == false }.count
        title = messages.first?.content ?? "new conversation"
        content = count > 1 ? messages[1].content! : "no messages"
        created = conversation.created?.formatted() ?? ""
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                if let command = conversation.command {
                    HStack {
                        Text(command.icon ?? "✨")
                        Text(command.name ?? "")
                    }
                    .foregroundColor(.textSubdued)
                    .font(.system(size: 12))
                }
                Text(title)
                    .lineLimit(1)
                VStack(alignment: .leading, spacing: 5) {
                    Text(content)
                        .lineLimit(2)
                    Text(created)
                }
                .font(.system(size: 12))
                .foregroundColor(.textSubdued)
            }
            Spacer(minLength: 20)
            Text(String(count)).frame(width: 50, height: 50)
                .background(.backgroundSecondary)
                .foregroundColor(.textBase)
                .cornerRadius(25)
        }
        .contentShape(Rectangle())
        #if os(macOS)
            .padding(10)
            .background(.backgroundPrimary)
            .cornerRadius(10)
        #endif
    }
}
