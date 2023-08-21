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
    @AppStorage("apiToken") var apiToken = UserDefaults.standard.apiToken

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
                                .padding(.bottom, 15)
                                .id(message.id)
                        }
                        Text("END")
                            .id("bottom")
                            .padding(.bottom, 20)
                            .foregroundStyle(.textNeutral)
                            .font(.system(size: 12))
                            .italic()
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
                AnimateInfiChat()
                Spacer()
//                VStack(alignment: .leading, spacing: 3) {
//                    Text("Vitural Girl Freind").font(.system(size: 14))
//                    Text("make me not lonely").foregroundStyle(.textSubdued).font(.system(size: 12))
//                }
//                .frame(maxWidth: .infinity)
//                .frame(alignment: .leading)
//                .padding(10)
//                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.borderSubdued, lineWidth: 0.5))
//
//                VStack(alignment: .leading, spacing: 3) {
//                    Text("Vitural Girl Freind").font(.system(size: 14))
//                    Text("make me not lonely").foregroundStyle(.textSubdued).font(.system(size: 12))
//                }
//                .frame(maxWidth: .infinity)
//                .padding(10)
//                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.borderNeutral, lineWidth: 0.5))
            }
            .padding(30)
        }
    }

    func scrollToBottom(_ scroll: ScrollViewProxy) {
        DispatchQueue.main.async {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                scroll.scrollTo("bottom", anchor: .bottom)
            }
        }
    }
}
