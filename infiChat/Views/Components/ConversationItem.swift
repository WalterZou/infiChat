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
        let messages = conversation.messages?.allObjects as? [Message] ?? []
        count = messages.count
        title = messages.first?.content ?? "new conversation"
        content = count > 1 ? messages[1].content! : "no messages"
        created = conversation.created?.formatted() ?? ""
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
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
        #if os(macOS)
        .padding(.vertical, 10)
        .overlay(Rectangle().frame(width: nil, height: 0.5, alignment: .top).foregroundColor(.borderSubdued), alignment: .bottom)
        #endif
    }
}
