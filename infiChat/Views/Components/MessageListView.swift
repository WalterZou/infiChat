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

struct MessageListView: View {
    @ObservedObject var chatData: ChatDataController
    @State private var contentHeight: CGFloat = 0
    @State private var isScrollable = false
    @State private var deltaHeight: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { scroll in
                ScrollView {
                    LazyVStack(spacing: 15) {
                        ForEach(chatData.messages) { message in
                            MessageView(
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
                    }

                    withAnimation {
                        scroll.scrollTo("BottomAnchor")
                    }
                }
            }
        }
    }
}
