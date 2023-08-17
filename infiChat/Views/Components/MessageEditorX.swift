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

    var showMenuButton: Bool {
        withAnimation {
            let trimmedMessage = appState.typingMessage.trimmingCharacters(in: .whitespacesAndNewlines)
            return !appState.isResponding && (trimmedMessage.isEmpty || trimmedMessage == "/")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            MessageEditorToolbar()
            HStack(spacing: 10) {
                #if os(iOS)
//                CommandSearchPanelToggleButton()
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
