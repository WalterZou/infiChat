//
//  MessageListView.swift
//  infiChat
//
//  Created by Walter on 2023/6/28.
//

import SwiftUI

extension View {
    @ViewBuilder
    func readSize(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        onChange(geometry.size)
                    }
                    .onChange(of: geometry.size) { newSize in
                        onChange(newSize)
                    }
            }
        )
    }
}

struct MessageList: View {
    @EnvironmentObject var chatData: ChatData
    @State private var contentHeight: CGFloat = 0
    @State private var isScrollable = false
    @State private var deltaHeight: CGFloat = 0

    var body: some View {
        if !chatData.messages.isEmpty {
            GeometryReader { geometry in
                ScrollViewReader { scroll in
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(chatData.messages) { message in
                                MessageItem(
                                    message: message,
                                    chatData: chatData
                                )
                                .id(message.id)
                            }
                        }
                        .readSize { size in
                            contentHeight = size.height
                            isScrollable = size.height > geometry.size.height
                        }
                        .padding(.vertical, 20)
                        Spacer()
                            .padding(.top, 20)
                            .id("BottomAnchor")
                    }
                    .onChange(of: contentHeight) { _ in
                        guard isScrollable else { return }
                        if (contentHeight - deltaHeight) > 20 {
                            deltaHeight = contentHeight
                            withAnimation(.easeInOut(duration: 0.2)) {
                                scroll.scrollTo("BottomAnchor")
                            }
                        }
                    }
                }
            }
        } else {
            Spacer()
            VStack {
                Image("infiChat").font(.system(size: 64))
                Text("Chat Infinitely").font(.system(size: 10))
            }
            .foregroundColor(Color("SecondaryFGColor"))
            Spacer()
        }
    }
}
