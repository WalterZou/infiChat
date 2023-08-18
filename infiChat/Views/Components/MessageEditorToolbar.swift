//
//  MessageEditorToolbar.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorToolbar: View {
    @EnvironmentObject var appState: AppState
    var body: some View {
        HStack(spacing: 15) {
//            CommandSearchPanelToggleButton()

            Button(action: {
                appState.createNewConversation()
            }) {
                Image(systemName: "plus.bubble")
            }
            .buttonStyle(.plain)
            .help("NewChat")
            Spacer()
            Button(action: {
                appState.uniSheetView = AnyView(Commands().padding(.top, 40))
            }) {
                Image(systemName: "sparkles.rectangle.stack")
            }
            .buttonStyle(.plain)
            .help("Manage Commands")

            Button(action: {
                appState.uniSheetView = AnyView(History().padding(.top, 40))
            }) {
                Image(systemName: "clock.arrow.circlepath")
            }
            .buttonStyle(.plain)
            .help("History")

            Button(action: {
                appState.uniSheetView = AnyView(Settings().padding(.top, 40))
            }) {
                Image(systemName: "gear")
            }
            .buttonStyle(.plain)
            .help("Settings")
        }
        .font(.system(size: 16))
        .foregroundColor(.textSubdued)
        .padding(EdgeInsets(top: 5, leading: 15, bottom: 5, trailing: 15))
    }
}

#Preview {
    MessageEditorToolbar()
}
