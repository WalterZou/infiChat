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
                #if os(macOS)
                HStack(spacing: 15) {
                    Button(action: {
                        appState.createNewConversation()
                    }) {
                        Image(systemName: "plus.bubble")
                    }
                    .buttonStyle(.plain)
                    .help("NewChat")
                    Button(action: {
                        togglePopups("Prompts")
                    }) {
                        Image(systemName: "sparkles")
                    }
                    .buttonStyle(.plain)
                    .help("Prompts")
                    Button(action: {
                        togglePopups("ChatHistory")
                    }) {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    .buttonStyle(.plain)
                    .help("History")
                    Button(action: {
                        togglePopups("Settings")
                    }) {
                        Image(systemName: "gear")
                    }
                    .buttonStyle(.plain)
                    .help("Settings")
                    Spacer()
                }
                .font(.system(size: 16))
                .padding(.horizontal, 15)
                .padding(.vertical, 5)
                #endif
                MessageEditor()
            }
            #if os(iOS)
            .sheet(isPresented: $showPrompts) {
                Prompts().presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showChatHistory) {
                ChatHistory(show: $showChatHistory).presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showSettings) {
                Settings().presentationDetents([.medium, .large])
            }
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
                    Prompts().padding(.top, 40)
                } customize: {
                    $0.type(.floater()).closeOnTap(false)
                }
                .popup(isPresented: $showChatHistory) {
                    ChatHistory(show: $showChatHistory).padding(.top, 40)
                } customize: {
                    $0.type(.floater()).closeOnTap(false)
                }
                .popup(isPresented: $showSettings) {
                    Settings().padding(.top, 40)
                } customize: {
                    $0.type(.floater()).closeOnTap(false)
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
