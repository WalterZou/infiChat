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
        // #if os(macOS)
        // HStack(spacing: 15) {
//    Button(action: {
//        appState.createNewConversation()
//    }) {
//        Image(systemName: "plus.bubble")
//    }
//    .buttonStyle(.plain)
//    .help("NewChat")
//    Button(action: {
//        appState.tooglePopupView("Prompts")
//    }) {
//        Image(systemName: "sparkles")
//    }
//    .buttonStyle(.plain)
//    .help("Prompts")
//    Button(action: {
//        appState.tooglePopupView("ChatHistory")
//    }) {
//        Image(systemName: "clock.arrow.circlepath")
//    }
//    .buttonStyle(.plain)
//    .help("History")
//    Button(action: {
//        appState.tooglePopupView("Settings")
//    }) {
//        Image(systemName: "gear")
//    }
//    .buttonStyle(.plain)
//    .help("Settings")
//    Spacer()
        // }
        // .font(.system(size: 16))
        // .foregroundColor(.textSubdued)
        // .padding(.horizontal, 15)
        // .padding(.vertical, 5)
        // #endif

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
                    ChatHistory()
                case "Settings":
                    Settings()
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
