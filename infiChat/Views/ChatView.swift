//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import SwiftUI

struct ChatView: View {
    @ObservedObject var chatData = ChatData()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                MessageListView(chatData: chatData)
                MessageEditorView(chatData: chatData)
            }
            .background(Color("PageBGColor"))
            .toolbar {
                #if os(iOS)
                    ToolbarItem(placement: .automatic) {
                        Menu(content: {
                            NavigationLink {
                                PromptsView(chatData: chatData)
                            } label: {
                                Label("Prompts", systemImage: "sparkles")
                            }
                            NavigationLink {
                                ConversationsView(chatData: chatData)
                            } label: {
                                Label("History", systemImage: "clock.arrow.circlepath")
                            }

                            Button(action: {}) {
                                Label("Settings", systemImage: "gear")
                            }
                            Button(action: { chatData.createNewConversation() }) {
                                Label("New Chat", systemImage: "plus")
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
                            PromptsView(chatData: chatData)
                        } label: {
                            Label("Prompts", systemImage: "sparkles")
                        }
                        .help("Prompts")
                    }
                    ToolbarItem {
                        NavigationLink {
                            ConversationsView(chatData: chatData)
                        } label: {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        .help("History")
                    }
                    ToolbarItem {
                        Button(action: {}) {
                            Label("Settings", systemImage: "gearshape")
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
        ChatView().previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro Max"))
        ChatView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "Macbook Pro 16"))
    }
}
