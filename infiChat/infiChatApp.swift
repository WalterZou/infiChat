//
//  infiChatApp.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import SwiftUI

@main
struct infiChatApp: App {
    @ObservedObject var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ChatView()
                .background(.backgroundPrimary)
                .foregroundStyle(.textBase)
                .environmentObject(appState)
        }
        #if os(macOS)
        .defaultSize(width: 400, height: 600)
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}
