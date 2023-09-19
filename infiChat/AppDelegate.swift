//
//  AppDelegate.swift
//  infiChat
//
//  Created by Walter on 2023/9/15.
//
#if os(macOS)
import AppKit
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    func applicationWillFinishLaunching(_ notification: Notification) {}
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        initMenuBar()
//        hideTitleBar()
//        hideDockIcon()
    }
    
    func hideTitleBar() {
        guard let window = NSApplication.shared.windows.first else { assertionFailure(); return }
        window.standardWindowButton(.closeButton)?.isHidden = true
        window.standardWindowButton(.miniaturizeButton)?.isHidden = true
        window.standardWindowButton(.zoomButton)?.isHidden = true
    }
    
    func initMenuBar() {
        let statusBar = NSStatusBar.system
        statusItem = statusBar.statusItem(withLength: CGFloat(NSStatusItem.variableLength))
        statusItem.button?.image = NSImage(named: "MenuBarIcon")
        statusItem.button?.target = self
        statusItem.button?.action = #selector(toggleApp)
    }
    
    func hideDockIcon() {
        let activationPolicy = NSApplication.ActivationPolicy.regular
        // 隐藏 Dock 图标
        NSApplication.shared.setActivationPolicy(.accessory)
        
        // 显示 Dock 图标
//        NSApplication.shared.setActivationPolicy(activationPolicy)
    }
    
    @objc func toggleApp() {
        if NSApplication.shared.isActive {
            NSApplication.shared.hide(nil)
        } else {
            NSApplication.shared.activate(ignoringOtherApps: true)
        }
    }
}
#endif
