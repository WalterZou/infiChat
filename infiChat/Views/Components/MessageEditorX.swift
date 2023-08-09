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
            if showPromptsPanel() {
                PromptSearchPanel()
            }
            #if os(macOS)
                MessageEditorToolbar()
            #endif

            HStack(spacing: 10) {
                #if os(iOS)
                    NavigationMenuButton()
                #endif
                MessageEditorTextEditor()
                MessageEditorSubmitButton()
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 5)
            #if os(iOS)
                .background(.backgroundPrimary)
            #endif
                .shadow(color: .backgroundPrimary.opacity(0.2), radius: 4, x: 0, y: -2)
        }
        #if os(macOS)
        .padding(.bottom, 10)
        #endif

        #if os(macOS)
        .background(.ultraThinMaterial)
        .cornerRadius(tl: 15, tr: 15)
        #endif
    }

    private func showPromptsPanel() -> Bool {
        return withAnimation(.spring) {
            !appState.filteredPrompts.isEmpty || appState.focusedPrompt != nil
        }
    }
}

#Preview {
    MessageEditorX().environmentObject(AppState())
}
