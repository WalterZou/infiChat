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
            Image(systemName: "line.3.horizontal").foregroundColor(.secondaryFG.opacity(0.3))
            VStack(alignment: .leading) {
                HStack {
                    Text(prompt.name ?? "")
                    Spacer()
                }
                HStack {
                    Rectangle()
                        .frame(width: 4)
                        .foregroundColor(.secondaryFG.opacity(0.2))
                    Text(prompt.content!)
                        .lineLimit(2)
                }
                .font(.system(size: 14))
                .foregroundColor(.secondaryFG)
            }
            .padding(.vertical, 10)

            Image(systemName: "chevron.right")
                .foregroundColor(.secondaryFG.opacity(0.3))
        }
    }
}
