//
//  PromptSearchPanelToggleButton.swift
//  infiChat
//
//  Created by Walter on 2023/8/11.
//

import SwiftUI

struct PromptSearchPanelToggleButton: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Button(action: {
            withAnimation {
                appState.filteredPrompts = appState.filteredPrompts.isEmpty ? Array(appState.prompts) : []
            }
        }) {
            Image(systemName: "sparkles.rectangle.stack")
        }
        .buttonStyle(.plain)
        .frame(width: 30, height: 30)
        .foregroundStyle(.textSubdued)
        .help("Select Prompts")
    }
}

#Preview {
    PromptSearchPanelToggleButton()
}
