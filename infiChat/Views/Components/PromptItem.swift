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
            Text(prompt.icon ?? "✨").frame(width: 40, height: 40).font(.system(size: 32))
            VStack(alignment: .leading) {
                HStack {
                    Text(prompt.name ?? "")
                    Spacer()
                }
                HStack {
                    Rectangle()
                        .frame(width: 4)
                        .foregroundColor(.borderSubdued)
                        .frame(height: 32)
                    Text(prompt.content!)
                        .lineLimit(2)
                }
                .font(.system(size: 14))
                .foregroundStyle(.textSubdued)
            }
            .padding(.vertical, 10)
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.borderSubdued)
                .padding(.leading, 10)
        }
        .contentShape(Rectangle())
        #if os(macOS)
            .padding(10)
            .background(.backgroundNeutral)
            .cornerRadius(5)
        #endif
    }
}
