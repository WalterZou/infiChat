//
//  infiChatApp.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import SwiftUI
#if os(macOS)
    import AppKit

    class AppDelegate: NSObject, NSApplicationDelegate {
        var chatData: ChatData?
        func applicationDidBecomeActive(_ notification: Notification) {
            let pasteBoard = NSPasteboard.general
            if let clipboardString = pasteBoard.string(forType: .string) {
                chatData?.typingMessage = clipboardString
                pasteBoard.clearContents()
            }
        }
    }
#endif

@main
struct infiChatApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject var chatData = ChatData()
    #if os(macOS)
        let appDelegate = AppDelegate()

        init() {
            appDelegate.chatData = chatData
        }
    #endif
    var body: some Scene {
        WindowGroup {
            ChatView(chatData: chatData)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onAppear {
                    #if os(macOS)
                        NSApplication.shared.delegate = appDelegate
                        appDelegate.chatData = chatData
                    #endif
                }
        }
    }
}
