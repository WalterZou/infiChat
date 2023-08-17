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
        if let selectedCommand = appState.selectedCommand {
            HStack {
                HStack {
                    Text(selectedCommand.icon ?? "✨")
                    Text(selectedCommand.name ?? "")
                }
                .fontWeight(appState.commandMode == .contextual ? .bold : .regular)
                .foregroundStyle(appState.commandMode == .contextual ? .action : .textBase)
                .onTapGesture {
                    appState.selectedCommand = nil
                }
                Spacer()
                HStack {
                    Image(systemName: appState.commandMode == .contextless ? "circlebadge.2" : "circlebadge.2.fill")
                        .foregroundStyle(.action)
                    Text(appState.commandMode == .contextual ? "Contextless Mode" : "Contextual Mode")
                }
                .foregroundStyle(.textSubdued)
                .onLongPressGesture {
                    appState.toggleCommandMode()
                    impactFeedback()
                }
                .onTapGesture {}
            }
            .font(.system(size: 12))
            .padding(.horizontal, 15)
            .padding(.top, 10)
        }
        #if os(macOS)
            Divider().frame(height: 0.5).background(.borderNeutral).padding(.top, 10).padding(.bottom, 5)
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

        #endif
    }
}

#Preview {
    MessageEditorToolbar()
}
