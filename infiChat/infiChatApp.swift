//
//  infiChatApp.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import SwiftUI
#if os(macOS)
    import AppKit
    import HotKey
#endif

@main
struct infiChatApp: App {
    let persistenceController = PersistenceController.shared
    @ObservedObject var chatData = ChatData()

    #if os(macOS)
        let hotKey: HotKey
        init() {
            hotKey = HotKey(key: .space, modifiers: [.command, .option])
            hotKey.keyDownHandler = { [chatData] in
                NSApplication.shared.activate(ignoringOtherApps: true)
                let pasteBoard = NSPasteboard.general
                if let clipboardString = pasteBoard.string(forType: .string) {
                    chatData.typingMessage = clipboardString
                    pasteBoard.clearContents()
                }
            }
        }

    #endif

    var body: some Scene {
        WindowGroup {
            ChatView()
                .background(Color("PageBGColor"))
                .environmentObject(chatData)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onAppear {}
        }
    }
}
