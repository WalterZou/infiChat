//
//  NavigationMenu.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct NavigationMenuButton: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Menu {
            Section {
                Button(action: {
                    appState.uniSheetView = AnyView(Settings().presentationDetents([.medium, .large]))
                }) {
                    Label("Settings", systemImage: "gear")
                }

                Button(action: {
                    appState.uniSheetView = AnyView(Commands())
                }) {
                    Label("AI Commands", systemImage: "sparkles.rectangle.stack.fill")
                }
                Button(action: {
                    appState.uniSheetView = AnyView(History().presentationDetents([.medium, .large]))
                }) {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
            }
            Section {
                Button(action: {
                    appState.createNewConversation()
                }) {
                    Label("NewChat", systemImage: "plus.bubble")
                }
            }

        } label: {
            Image(systemName: "ellipsis")
                .frame(width: 30, height: 30)
                .font(.system(size: 20))
                .foregroundColor(.textBase)
        }

        .frame(width: 30, height: 30)
    }
}

#Preview {
    NavigationMenuButton()
}
