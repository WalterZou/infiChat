//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import SwiftUI

struct ChatView: View {
    @EnvironmentObject var chatData: ChatData

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                MessageList()
                MessageEditor()
            }
            .background(Color("PageBGColor"))
            .toolbar {
                #if os(iOS)
                    ToolbarItem(placement: .automatic) {
                        Menu(content: {
                            Button(action: { chatData.createNewConversation() }) {
                                Label("New Chat", systemImage: "plus")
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

                        }) {
                            Image(systemName: "ellipsis")
                                .frame(width: 36, height: 36)
                                .background(Color("ContentBGColor").opacity(0.8))
                                .cornerRadius(5)
                        }
                    }
                #endif
                #if os(macOS)
                    ToolbarItem {
                        Button(action: { chatData.createNewConversation() }) {
                            Label("NewChat", systemImage: "eraser")
                        }
                        .help("NewChat")
                    }
                    ToolbarItem {
                        NavigationLink {
                            Prompts()
                        } label: {
                            Label("Prompts", systemImage: "sparkles")
                        }
                        .help("Prompts")
                    }
                    ToolbarItem {
                        NavigationLink {
                            ChatHistory()
                        } label: {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        .help("History")
                    }
                    ToolbarItem {
                        NavigationLink {
                            Settings()
                        } label: {
                            Label("Settings", systemImage: "gear")
                        }
                        .help("Settings")
                    }
                #endif
            }
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environmentObject(ChatData()).previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro Max"))
        ChatView().environmentObject(ChatData()).environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "Macbook Pro 16"))
    }
}
