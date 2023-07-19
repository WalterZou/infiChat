//
//  AppDelegate.swift
//  infiChat
//
//  Created by Walter on 2023/7/19.
//

// #if os(macOS)
//     import AppKit
//     import HotKey

//     class AppDelegate: NSObject, NSApplicationDelegate {
//         var chatData: ChatData?
//         func applicationDidBecomeActive(_: Notification) {
//             let pasteBoard = NSPasteboard.general
//             if let clipboardString = pasteBoard.string(forType: .string) {
//                 chatData?.typingMessage = clipboardString
//                 pasteBoard.clearContents()
//             }

//             let hotKey = HotKey(key: .space, modifiers: [.command, .option])
//             print(hotKey)

//             hotKey.keyDownHandler = {
//                 print("hotKey")
//                 NSApplication.shared.activate(ignoringOtherApps: true)
//             }
//         }
//     }
// #endif
