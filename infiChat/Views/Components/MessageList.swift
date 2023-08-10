//
//  MessageListView.swift
//  infiChat
//
//  Created by Walter on 2023/6/28.
//

import SwiftUI

struct MessageList: View {
    @EnvironmentObject var appState: AppState
    @State private var contentHeight: CGFloat = 0
    @State private var scrollViewHeight: CGFloat = 0
    @State private var previousContentHeight: CGFloat = 0
    @State private var keyboardHeight: CGFloat = 0

    private var spacerHeight: CGFloat {
        withAnimation {
            max(0, scrollViewHeight - contentHeight)
        }
    }

    var body: some View {
        if !appState.messages.isEmpty {
            ScrollViewReader { scroll in
                ScrollView {
                    Rectangle().frame(height: spacerHeight).opacity(0)
                    VStack(spacing: 0) {
                        ForEach(appState.messages, id: \.id) { message in
                            MessageItem(message: message)
                                .padding(.bottom, message.id == appState.messages.last?.id && appState.selectedPrompt != nil ? 55 : 15)
                                .id(message.id)
                        }
                    }
                    .readSize { size in
                        contentHeight = size.height
                    }
                    .onChange(of: contentHeight) { newHeight in
                        guard appState.isResponding else { return }
                        if newHeight - previousContentHeight > 10 {
                            scrollToBottom(scroll)
                            previousContentHeight = newHeight
                        }
                    }
                }
                .readSize { size in
                    scrollViewHeight = size.height
                }

                .onChange(of: scrollViewHeight) { _ in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        scrollToBottom(scroll)
                    }
                }
                #if os(iOS)
                .scrollDismissesKeyboard(.interactively)
                #endif
                .onAppear {
                    scrollToBottom(scroll)
                }
            }

        } else {
            VStack {
                Spacer()
                Image("infiChat").font(.system(size: 64))
                Text("Chat Infinitely").font(.system(size: 10))
                Spacer()
            }
            .foregroundStyle(
                LinearGradient(
                    colors: [.blue, Color(.accent), .pink],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
        }
    }

    func scrollToBottom(_ scroll: ScrollViewProxy) {
        DispatchQueue.main.async {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                scroll.scrollTo(appState.messages.last?.id, anchor: .bottom)
            }
        }
    }
}
