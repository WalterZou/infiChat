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
    @State private var keyboardHeight: CGFloat = 0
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
                    .padding(.bottom, 100)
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
#if os(iOS)
                    NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { notification in
                        if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                            withAnimation(.smooth) {
                                keyboardHeight = keyboardFrame.height
                                scroll.scrollTo(appState.messages.last?.id, anchor: .bottom)
                            }
                        }
                    }
                    NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                        withAnimation {
                            keyboardHeight = 0
                        }
                    }
#endif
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
}
