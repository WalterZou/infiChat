//
//  PromptLibraryItem.swift
//  infiChat
//
//  Created by Walter on 2023/8/7.
//

import SwiftUI

struct PromptLibraryItem: View {
    @EnvironmentObject var appState: AppState
    @State var prompt: PromptInLibrary
    @State var imported = false
    var body: some View {
        HStack(spacing: 0) {
            VStack {
                Text(prompt.icon).font(.system(size: 24))
            }
            .frame(width: 40)
            VStack(alignment: .leading) {
                Text(prompt.name)
                Text(prompt.desc)
                    .lineLimit(3)
                    .foregroundColor(.textSubdued)
                    .font(.system(size: 12))
            }
            Spacer()
            Button(action: {
                importPrompt()
            }, label: {
                Image(systemName: imported ? "checkmark.circle.fill" : "plus.circle")
                    .foregroundColor(.textSubdued)

            })
            .buttonStyle(.plain)
            .disabled(imported)
        }
        .padding(.vertical, 10)
        #if os(macOS)
            .padding(10)
            .background(.backgroundNeutral)
            .cornerRadius(5)
        #endif
    }

    func importPrompt() {
        let newPrompt = appState.store.newPrompt(name: prompt.name, content: prompt.content, icon: prompt.icon)
        appState.prompts.insert(newPrompt, at: 0)
        imported = true
    }
}
