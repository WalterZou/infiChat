//
//  CommandSearchPanelToggleButton.swift
//  infiChat
//
//  Created by Walter on 2023/8/11.
//

import SwiftUI

struct CommandSearchPanelToggleButton: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Button(action: {
            if appState.commands.isEmpty {
                appState.uniSheetView = AnyView(Commands())
            } else {
                withAnimation {
                    appState.filteredCommands = appState.filteredCommands.isEmpty ? Array(appState.commands) : []
                }
            }
        }) {
            Image(systemName: "sparkles.rectangle.stack")
        }
        .buttonStyle(.plain)
        .frame(width: 30, height: 30)
        .foregroundStyle(.textSubdued)
        .help("Select Commands")
    }
}

#Preview {
    CommandSearchPanelToggleButton()
}
