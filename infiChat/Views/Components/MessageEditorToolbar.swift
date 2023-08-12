//
//  MessageEditorToolbar.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorToolbar: View {
    @EnvironmentObject var appState: AppState
    var body: some View {
        HStack(spacing: 15) {
            PromptSearchPanelToggleButton()
            Spacer()

            Button(action: {
                appState.createNewConversation()
            }) {
                Image(systemName: "plus.bubble")
            }
            .buttonStyle(.plain)
            .help("NewChat")

            Button(action: {
                appState.tooglePopupView("Prompts")
            }) {
                Image(systemName: "sparkles")
            }
            .buttonStyle(.plain)
            .help("Manage Prompts")

            Button(action: {
                appState.tooglePopupView("ChatHistory")
            }) {
                Image(systemName: "clock.arrow.circlepath")
            }
            .buttonStyle(.plain)
            .help("History")

            Button(action: {
                appState.tooglePopupView("Settings")
            }) {
                Image(systemName: "gear")
            }
            .buttonStyle(.plain)
            .help("Settings")
        }
        .font(.system(size: 16))
        .foregroundColor(.textSubdued)
        .padding(EdgeInsets(top: 10, leading: 20, bottom: 5, trailing: 20))
    }
}

#Preview {
    MessageEditorToolbar()
}
