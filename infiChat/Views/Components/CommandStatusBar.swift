//
//  CommandStatusBar.swift
//  infiChat
//
//  Created by Walter on 2023/8/18.
//

import SwiftUI

struct CommandStatusBar: View {
    @EnvironmentObject var appState: AppState

    var hasInlineCommand: Bool {
        withAnimation(.easeInOut) {
            appState.inlineCommand != nil
        }
    }

    var inlineCommand: Command? {
        withAnimation(.easeInOut) {
            appState.inlineCommand
        }
    }

    var globalCommand: Command? {
        withAnimation(.easeInOut) {
            appState.globalCommand
        }
    }

    var body: some View {
        HStack {
            if let command = inlineCommand {
                CommandIndicator(command: command, isInlineCommand: true, isReactive: true)
            }

            if let command = globalCommand, !hasInlineCommand {
                CommandIndicator(command: command, isInlineCommand: false, isReactive: true)
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 5)
    }
}

#Preview {
    CommandStatusBar()
}
