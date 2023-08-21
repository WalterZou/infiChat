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
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}
