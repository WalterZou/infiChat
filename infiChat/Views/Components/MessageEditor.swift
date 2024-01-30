//
//  MessageEditor.swift
//  infiChat
//
//  Created by Walter on 2023/8/8.
//

import PopupView
import SwiftUI
#if os(macOS)
    import AppKit
#endif

struct MessageEditor: View {
    @EnvironmentObject var appState: AppState
    @State private var mouseOrigin = CGPoint.zero

    var showMenuButton: Bool {
        withAnimation {
            let trimmedMessage = appState.typingMessage.trimmingCharacters(in: .whitespacesAndNewlines)
            return !appState.isResponding && (trimmedMessage.isEmpty || trimmedMessage == "@")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            #if os(macOS)
                MessageEditorToolbar()
            #endif
            HStack(spacing: 10) {
                MessageInputBox()
                #if os(macOS)
                    MessageSubmitButton()
                #else
                    if showMenuButton {
                        NavigationMenu()
                    } else {
                        MessageSubmitButton()
                    }
                #endif
            }
            .padding(.horizontal, 15)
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
    MessageEditor().environmentObject(AppState())
}
