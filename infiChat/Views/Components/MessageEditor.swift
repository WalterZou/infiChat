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
            return !appState.isResponding && (trimmedMessage.isEmpty || trimmedMessage == "/")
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
        .gesture(
            DragGesture()
                .onChanged { dragEvent in
                    let dragTranslation = dragEvent.translation
                    let window = NSApplication.shared.windows.first!
                    var windowFrame = window.frame
                    let newOrigin = CGPoint(
                        x: windowFrame.origin.x + dragTranslation.width,
                        y: windowFrame.origin.y - dragTranslation.height
                    )
                    windowFrame.origin = newOrigin
                    NSApplication.shared.windows.first?.setFrame(windowFrame, display: true)
                }
        )
        .padding(.bottom, 10)
        #endif
        .background(.backgroundPrimary)
    }
}

#Preview {
    MessageEditor().environmentObject(AppState())
}
