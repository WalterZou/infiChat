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
#if os(iOS)
func impactFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle? = .soft) {
    guard let style = style else { return }
    let generator = UIImpactFeedbackGenerator(style: style)
    generator.impactOccurred()
}

#elseif os(macOS)
func impactFeedback() {}
#endif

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
