//
//  MessageEditorX.swift
//  infiChat
//
//  Created by Walter on 2023/8/8.
//

import PopupView
import SwiftUI
#if os(macOS)
import AppKit
#endif

struct MessageEditorX: View {
    @EnvironmentObject var appState: AppState
    @AppStorage("apiToken") var apiToken = UserDefaults.standard.apiToken
    var showMenuButton: Bool {
        withAnimation {
            let trimmedMessage = appState.typingMessage.trimmingCharacters(in: .whitespacesAndNewlines)
            return !appState.isResponding && (trimmedMessage.isEmpty || trimmedMessage == "/")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if apiToken.isEmpty {
                NavigationLink {
                    Settings()
                } label: {
                    HStack {
                        Text("Set your API key first")
                        Image(systemName: "chevron.right.circle")
                    }
                    .foregroundColor(.accentColor)
                    .frame(minHeight: 44)
                }
            }

#if os(macOS)
            MessageEditorToolbar()
#endif
            HStack(spacing: 10) {
#if os(iOS)
                PromptSearchPanelToggleButton()
                MessageEditorTextEditor()

                if showMenuButton {
                    NavigationMenuButton()
                } else {
                    MessageEditorSubmitButton()
                }
#else
                MessageEditorTextEditor()
                MessageEditorSubmitButton()
#endif
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .shadow(color: .backgroundPrimary.opacity(0.2), radius: 4, x: 0, y: -2)
        }
#if os(macOS)
        .padding(.bottom, 10)
        .cornerRadius(tl: 15, tr: 15)
#endif
        .background(.backgroundPrimary)
    }
}

#Preview {
    MessageEditorX().environmentObject(AppState())
}
