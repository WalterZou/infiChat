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
    @State private var previousContentHeight: CGFloat = 0
    var body: some View {
        if !appState.messages.isEmpty {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(appState.messages, id: \.id) { message in
                            MessageItem(message: message)
                                .id(message.id)
                                .padding(.bottom, 15)
                        }
                    }
                    .readSize { size in
                        contentHeight = size.height
                    }
                    .padding(.vertical, 15)
                }
                #if os(iOS)
                .scrollDismissesKeyboard(.interactively)
                #endif
                .onAppear {
                    DispatchQueue.main.async {
                        withAnimation {
                            scroll.scrollTo(appState.messages.last?.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: contentHeight) { newHeight in
                    guard appState.isResponding else { return }
                    if newHeight - previousContentHeight > 10 {
                        withAnimation(.spring) {
                            scroll.scrollTo(appState.messages.last?.id, anchor: .bottom)
                        }
                        previousContentHeight = newHeight
                    }
                }
            }

        } else {
            Spacer()
            VStack {
                Image("infiChat").font(.system(size: 64))
                Text("Chat Infinitely").font(.system(size: 10))
            }
            .foregroundStyle(
                LinearGradient(
                    colors: [.blue, Color(.accent), .pink],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
            Spacer()
        }
    }
}
