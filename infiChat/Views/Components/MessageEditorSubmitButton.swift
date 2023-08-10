//
//  MessageEditorSubmitButton.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorSubmitButton: View {
    @EnvironmentObject var appState: AppState
    @State var isResponding: Bool = false

    private var showPromptButton: Bool {
        appState.typingMessage.trimmingCharacters(in: CharacterSet(charactersIn: "/")).isEmpty && !appState.isResponding
    }

    private var imageName: String {
        appState.isResponding ? "stop.circle.fill" : showPromptButton ? "sparkles.rectangle.stack" : "arrow.up.circle.fill"
    }

    var body: some View {
        Button(action: {
            buttonAction()
        }, label: {
            Image(systemName: imageName)
                .font(.system(size: showPromptButton ? 20 : 30))
                .frame(width: 30, height: 30)
                .foregroundStyle(showPromptButton ? .textSubdued : .accent)
        })
        .buttonStyle(.plain)
        .disabled(isResponding)
        .onChange(of: appState.isResponding) { _ in
            isResponding = appState.isResponding
        }
    }

    private func buttonAction() {
        if showPromptButton {
            withAnimation {
                appState.filteredPrompts = appState.filteredPrompts.isEmpty ? Array(appState.prompts) : []
            }
        } else {
            if appState.isResponding {
                appState.stopGenerating()
            } else {
                isResponding = true
                appState.startGenerateing(appState.selectedPrompt)
            }
        }
        impactFeedback()
    }
}

#Preview {
    MessageEditorSubmitButton()
}
