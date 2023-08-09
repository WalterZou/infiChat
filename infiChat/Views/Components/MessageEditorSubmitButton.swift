//
//  MessageEditorSubmitButton.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorSubmitButton: View {
    @EnvironmentObject var appState: AppState
    var body: some View {
        Button(action: {
            if appState.isResponding {
                appState.stopGenerating()
            } else {
                appState.startGenerateing(appState.focusedPrompt)
            }
            impactFeedback()
        }, label: {
            Image(systemName: appState.isResponding ? "stop.circle.fill" : "arrow.up.circle.fill")
                .resizable()
                .frame(width: 30, height: 30)
                .foregroundColor(.accentColor)
        })
        .buttonStyle(.plain)
        .disabled(isDisabled())
    }

    private func isDisabled() -> Bool {
        return !appState.isResponding && appState.typingMessage.isEmpty
    }
}

#Preview {
    MessageEditorSubmitButton()
}
