//
//  Utils.swift
//  infiChat
//
//  Created by Walter on 2023/7/28.
//
#if os(iOS)
    import UIKit
#elseif os(macOS)
    import AppKit
#endif

// iOS下调用手机震动反馈
var lastImpactTime: Date?
func impactFeedback() {
    #if os(iOS)
        guard UserDefaults.standard.hapticFeedback else { return }
        let generator = UIImpactFeedbackGenerator(style: .soft)
        let now = Date()
        if let lastTime = lastImpactTime, now.timeIntervalSince(lastTime) < 0.05 {
            return
        }

        generator.impactOccurred()
        lastImpactTime = now

    #endif
}

// 获取粘贴板实例
#if os(iOS)
    func pasteBoard() -> UIPasteboard {
        return UIPasteboard.general
    }

#elseif os(macOS)
    func pasteBoard() -> NSPasteboard {
        return NSPasteboard.general
    }
#endif

// 获取粘贴板内容
func getPasteboardString() -> String? {
    #if os(iOS)
        return pasteBoard().string
    #elseif os(macOS)
        return pasteBoard().string(forType: .string)
    #endif
}

// 设置粘贴板内容
func setPasteboardString(_ string: String) {
    #if os(iOS)
        pasteBoard().string = string
    #elseif os(macOS)
        pasteBoard().clearContents()
        pasteBoard().setString(string, forType: .string)
    #endif
}

// 获取屏幕高度
func getScreenHeight() -> CGFloat {
    #if os(iOS)
        return UIScreen.main.bounds.height
    #elseif os(macOS)
        return NSScreen.main?.frame.height ?? 0
    #endif
}

enum CommandMode {
    case contextless
    case contextual
}
