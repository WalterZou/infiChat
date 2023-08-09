//
//  NavigationMenu.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct NavigationMenuButton: View {
    @EnvironmentObject var appState: AppState
    @AppStorage("apiToken") var apiToken = UserDefaults.standard.apiToken
    @State private var showPrompts: Bool = false
    @State private var showChatHistory: Bool = false
    @State private var showSettings: Bool = false

    var body: some View {
        Menu {
            Section {
                Button(action: {
                    appState.tooglePopupView("Settings")
                }) {
                    Label("Settings", systemImage: "gear")
                }

                Button(action: {
                    appState.tooglePopupView("Prompts")
                }) {
                    Label("Prompts", systemImage: "sparkles")
                }
                Button(action: {
                    appState.tooglePopupView("ChatHistory")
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
            Image(systemName: "sparkles.rectangle.stack")
                .frame(width: 30, height: 30)
                .font(.system(size: 20))
                .foregroundColor(.textSubdued)
        }
        .menuStyle(.borderlessButton)
        .frame(width: 30, height: 30)
        #if os(iOS)
            .sheet(isPresented: Binding<Bool>(get: { appState.popupViewName != nil }, set: { _ in appState.popupViewName = nil })) {
                switch appState.popupViewName {
                case "Prompts":
                    Prompts()
                case "ChatHistory":
                    ChatHistory().presentationDetents([.medium, .large])
                case "Settings":
                    Settings().presentationDetents([.medium, .large])
                default:
                    EmptyView()
                }
            }
        #endif
    }
}

#Preview {
    NavigationMenuButton()
}
