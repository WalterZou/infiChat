//
//  PromptsGrid.swift
//  infiChat
//
//  Created by Walter on 2023/8/1.
//

import ExyteGrid
import SwiftUI

struct PromptsGrid: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Grid(tracks: 3) {
            ForEach(appState.prompts) { prompt in
                HStack {
                    Text(prompt.name ?? "")
                }
                .font(.system(size: 12))
                .frame(width: 80, height: 30)
                .foregroundColor(.secondary)
                .background(.ultraThinMaterial)
                .onTapGesture {
                    if appState.typingMessage.isEmpty {
                    } else {
                        appState.startGenerateing(prompt)
                    }
                    impactFeedback()
                }
                .simultaneousGesture(
                    TapGesture(count: 2)
                        .onEnded {
                            appState.togglePromptMode(prompt)
                        }
                )
            }
        }
    }
}

#Preview {
    PromptsGrid().environmentObject(AppState())
}
