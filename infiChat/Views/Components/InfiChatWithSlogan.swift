//
//  InfiChatWithSlogan.swift
//  infiChat
//
//  Created by Walter on 2023/8/16.
//

import SwiftUI

struct InfiChatWithSlogan: View {
    var body: some View {
        VStack(spacing: 10) {
            Image("infiChat").font(.system(size: 72)).foregroundStyle(.action)
            VStack(spacing: 2) {
                HStack(spacing: 3) {
                    Text("Chat")
                    ZStack(alignment: .topTrailing) {
                        Text("Infinitely")
                        Image(systemName: "infinity")
                            .foregroundStyle(.action)
                            .font(.system(size: 8))
                            .fontWeight(.bold)
                            .offset(x: 14, y: 2)
                    }
                }
                Text("With")
                ZStack(alignment: .topTrailing) {
                    Text("AI Commands")
                    Image(systemName: "sparkles")
                        .foregroundStyle(.action)
                        .font(.system(size: 10))
                        .offset(x: 12, y: -2)
                }
            }
            .foregroundStyle(.textSubdued)
            .font(.system(size: 12))
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

#Preview {
    InfiChatWithSlogan()
}
