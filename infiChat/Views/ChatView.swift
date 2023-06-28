//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import CoreData
import SwiftUI

struct ChatView: View {
    @ObservedObject var chatData = ChatDataController()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                MessageListView(chatData: chatData)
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
