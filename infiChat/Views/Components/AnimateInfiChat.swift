//
//  AnimateInfiChat.swift
//  infiChat
//
//  Created by Walter on 2023/8/16.
//

import SwiftUI

struct AnimateInfiChat: View {
    @State var textIsAppName: Bool = true
    var body: some View {
        VStack {
            Image("infiChat").font(.system(size: 60)).foregroundStyle(.action).opacity(textIsAppName ? 0.8 : 1)
            if textIsAppName {
                Text("infiChat")
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                VStack {
                    Text("Chat Infinitely")
                    HStack {
                        Image(systemName: "infinity").foregroundStyle(.action)
                        Text("with")
                        Image(systemName: "sparkle").foregroundStyle(.action)
                    }
                    Text("AI Commands")
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .font(.system(size: 14))
        .foregroundStyle(.textSubdued)
        .onTapGesture {
            toggleText()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring(duration: 1)) {
                    toggleText()
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.spring(duration: 1)) {
                    toggleText()
                }
            }
        }
    }

    func toggleText() {
        withAnimation(.spring(duration: 1)) {
            textIsAppName.toggle()
        }
    }
}

#Preview {
    AnimateInfiChat()
}
