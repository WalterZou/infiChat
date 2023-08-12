//
//  MessageEditorSubmitButton.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorSubmitButton: View {
    @EnvironmentObject var appState: AppState
    @State var isResponding: Bool = false

    private var imageName: String {
        withAnimation {
            isResponding ? "stop.circle.fill" : "arrow.up.circle.fill"
        }
    }

    var body: some View {
        Button(action: {
            impactFeedback()
            if appState.isResponding {
                appState.stopGenerating()
            } else {
                if !isResponding {
                    isResponding = true
                    appState.startGenerating(appState.selectedPrompt)
                }
            }
        }, label: {
            Image(systemName: imageName)
                .font(.system(size: 30))
                .frame(width: 30, height: 30)
                .foregroundStyle(.accent)
        })
        .buttonStyle(.plain)
        .onChange(of: appState.isResponding) { _ in
            isResponding = appState.isResponding
        }
    }
}

#Preview {
    MessageEditorSubmitButton()
}
