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
            .background(.pageBG)
            #if os(iOS)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Menu {
                            Button(action: {
                                appState.createNewConversation()
                            }) {
                                Label("NewChat", systemImage: "plus.bubble")
                            }

                            NavigationLink {
                                Prompts()
                            } label: {
                                Label("Prompts", systemImage: "sparkles")
                            }

                            NavigationLink {
                                ChatHistory()
                            } label: {
                                Label("History", systemImage: "clock.arrow.circlepath")
                            }

                            NavigationLink {
                                Settings()
                            } label: {
                                Label("Settings", systemImage: "gear")
                            }

                        } label: {
                            Image(systemName: "ellipsis")
                                .frame(width: 36, height: 36)
                                .background(.ultraThickMaterial)
                                .foregroundColor(.pageFG)
                                .cornerRadius(5)
                        }
                    }
                }

            #endif
            #if os(macOS)
                VStack(spacing: 0) {
                    MessageList()
                    MessageEditor()
                }
                .popup(isPresented: $showPrompts) {
                    Prompts().background(.ultraThinMaterial).cornerRadius(tl: 15, tr: 15)
                } customize: {
                    $0.position(.bottom)
                }
                .popup(isPresented: $showChatHistory) {
                    ChatHistory().background(.ultraThinMaterial).cornerRadius(tl: 15, tr: 15)
                } customize: {
                    $0.position(.bottom)
                }
                .popup(isPresented: $showSettings) {
                    Settings().background(.ultraThinMaterial).cornerRadius(15)
                } customize: {
                    $0.position(.center)
                }
                .frame(minWidth: 500, minHeight: 500)
                .toolbar {
                    ToolbarItem {
                        Button(action: { appState.createNewConversation() }) {
                            Label("NewChat", systemImage: "plus.bubble")
                        }
                        .help("NewChat")
                    }
                    ToolbarItem {
                        Button(action: {
                            showPrompts.toggle()
                            showChatHistory = false
                            showSettings = false
                        }) {
                            Label("Prompts", systemImage: "sparkles")
                        }
                        .help("Prompts")
                    }
                    ToolbarItem {
                        Button(action: {
                            showChatHistory.toggle()
                            showPrompts = false
                            showSettings = false

                        }) {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                    }
                    ToolbarItem {
                        Button(action: {
                            showSettings.toggle()
                            showChatHistory = false
                            showPrompts = false
                        }) {
                            Label("Settings", systemImage: "gear")
                        }
                    }
                }
            #endif
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environmentObject(AppState())
    }
}
