//
//  PromptItem.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct PromptItem: View {
    @State var prompt: Prompt
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HStack {
                    Text(prompt.name ?? "")
                    Spacer()
                }
                HStack {
                    Rectangle()
                        .frame(width: 4)
                        .foregroundColor(.textSubdued.opacity(0.2))
                    Text(prompt.content!)
                        .lineLimit(2)
                }
                .font(.system(size: 14))
                .foregroundColor(.textSubdued)
            }
            .padding(.vertical, 10)
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.textSubdued.opacity(0.3))
                .padding(.leading, 10)
        }
        #if os(macOS)
        .padding(10)
        .background(.backgroundNeutral)
        .cornerRadius(5)
        #endif
    }
}
