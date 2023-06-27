//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import CoreData
import SwiftUI

struct ChatView: View {
    @StateObject var chatData = ChatDataController()
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { scroll in
                    ScrollView {
                        Spacer()
                            .padding(.top, 10)
                            .id("TopAnchor")
                        LazyVStack(spacing: 15) {
                            ForEach(chatData.messages) { message in
                                MessageView(
                                    message: message,
                                    chatData: chatData)
                                    .id(message.id)
                            }
                        }
                        Spacer()
                            .padding(.top, 10)
                            .id("BottomAnchor")
                    }

                    .onChange(of: chatData.respondingMessage) { _ in
                        withAnimation {
                            scroll.scrollTo("BottomAnchor")
                        }
                    }
                }
                MessageEditorView(chatData: chatData)
            }
            .background(Color("PageBGColor"))

            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Menu(content: {
                        Button(action: {}) {
                            Label("Prompts", systemImage: "sparkles")
                        }
                        Button(action: {}) {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        Button(action: {}) {
                            Label("Settings", systemImage: "gear")
                        }
                        Button(action: { chatData.createNewChat() }) {
                            Label("New Chat", systemImage: "eraser")
                        }
                    }) {
                        Label("Actions", systemImage: "ellipsis")
                    }
                }
            }
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro Max"))
        ChatView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "Macbook Pro 16"))
    }
}
