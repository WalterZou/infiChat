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
            appState.selectedCommand != nil
        }
    }

    var body: some View {
        HStack {
            if hasInlineCommand, let command = appState.selectedCommand {
                CommandIndicator(command: command, isInlineCommand: true)
            }
            if let command = appState.conversation?.command, !hasInlineCommand {
                CommandIndicator(command: command, isInlineCommand: false)
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 5)
        .onTapGesture {
            appState.uniSheetView = AnyView(
                AboutCommand()
            )
        }
    }
}

#Preview {
    CommandStatusBar()
}
