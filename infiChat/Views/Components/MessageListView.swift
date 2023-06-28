//
//  MessageListView.swift
//  infiChat
//
//  Created by Walter on 2023/6/28.
//

import SwiftUI

struct MessageListView: View {
    @ObservedObject var chatData: ChatDataController
    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                Spacer()
                    .padding(.top, 10)
                    .id("TopAnchor")
                LazyVStack(spacing: 15) {
                    ForEach(chatData.messages) { message in
                        MessageView(
                            message: message,
                            chatData: chatData
                        )
                        .id(message.id)
                    }
                }
                Spacer()
                    .padding(.top, 10)
                    .id("BottomAnchor")
            }

            .onChange(of: chatData.respondingMessage) { _ in
                withAnimation {
                    scroll.scrollTo("BottomAnchor")
                }
            }
        }
    }
}
