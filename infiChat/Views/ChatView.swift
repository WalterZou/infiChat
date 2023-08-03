//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import PopupView
import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState
    @State private var showPrompts: Bool = false
    @State private var showChatHistory: Bool = false
    @State private var showSettings: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                MessageList()
                MessageEditor()
            }
            .frame(minWidth: 400, minHeight: 400)
            .sheet(isPresented: $showPrompts) {
                Prompts()
            }
            .sheet(isPresented: $showChatHistory) {
                ChatHistory()
            }
            .sheet(isPresented: $showSettings) {
                Settings()
            }
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Menu {
                        Section {
                            Button(action: {
                                togglePopups("Prompts")
                            }) {
                                Label("Prompts", systemImage: "sparkles")
                            }
                            Button(action: {
                                togglePopups("ChatHistory")
                            }) {
                                Label("History", systemImage: "clock.arrow.circlepath")
                            }
                            Button(action: {
                                togglePopups("Settings")
                            }) {
                                Label("Settings", systemImage: "gear")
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
                        Image(systemName: "ellipsis")
                            .frame(width: 36, height: 36)
                            .background(.ultraThinMaterial)
                            .foregroundColor(.textBase)
                            .cornerRadius(5)
                    }
                }
            }

            #else
            .popup(isPresented: $showPrompts) {
                    Prompts().background(.ultraThinMaterial).padding(.top, 40)
                } customize: {
                    $0.type(.floater(verticalPadding: 0, horizontalPadding: 0, useSafeAreaInset: false)).position(.bottom).closeOnTap(false)
                }
                .popup(isPresented: $showChatHistory) {
                    ChatHistory().background(.ultraThinMaterial).padding(.top, 40)
                } customize: {
                    $0.type(.floater(verticalPadding: 0, horizontalPadding: 0, useSafeAreaInset: false)).position(.bottom).closeOnTap(false)
                }
                .popup(isPresented: $showSettings) {
                    Settings().background(.ultraThinMaterial).padding(.top, 40)
                } customize: {
                    $0.type(.floater(verticalPadding: 0, horizontalPadding: 0, useSafeAreaInset: false)).position(.bottom).closeOnTap(false)
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(action: { appState.createNewConversation() }) {
                            Label("NewChat", systemImage: "eraser").font(.system(size: 16))
                        }
                        .help("NewChat")
                    }
                    ToolbarItem {
                        Button(action: {
                            togglePopups("Prompts")
                        }) {
                            Label("Prompts", systemImage: "sparkles")
                        }
                        .help("Prompts")
                    }
                    ToolbarItem {
                        Button(action: {
                            togglePopups("ChatHistory")
                        }) {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        .help("History")
                    }
                    ToolbarItem {
                        Button(action: {
                            togglePopups("Settings")
                        }) {
                            Label("Settings", systemImage: "gear")
                        }
                        .help("Settings")
                    }
                }
            #endif
        }
    }

    func togglePopups(_ viewName: String? = "") {
        withAnimation(.interactiveSpring) {
            switch viewName {
            case "Prompts":
                showPrompts.toggle()
                showChatHistory = false
                showSettings = false
            case "ChatHistory":
                showChatHistory.toggle()
                showPrompts = false
                showSettings = false
            case "Settings":
                showSettings.toggle()
                showChatHistory = false
                showPrompts = false
            default:
                showPrompts = false
                showChatHistory = false
                showSettings = false
            }
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environmentObject(AppState())
    }
}
