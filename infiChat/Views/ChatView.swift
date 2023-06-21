//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import CoreData
import SwiftUI

struct ChatView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Message.created, ascending: true)],
        animation: .default
    )
    private var messages: FetchedResults<Message>

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Prompt.name, ascending: true)],
        animation: .default
    )
    private var prompts: FetchedResults<Prompt>

    var body: some View {
        NavigationView {
            VStack {
                ScrollView {
                    VStack {
                        ForEach(messages) { message in
                            MessageView(message: message)
                        }
                    }
                    .padding(.vertical, 20)
                }
                .background(Color("DefaultBGColor"))
                MessageEditorView()
            }

#if os(iOS)
            .navigationBarTitle("infiChat", displayMode: .inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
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
                        Button(action: {}) {
                            Label("New Chat", systemImage: "eraser")
                        }
                    }, label: {
                        Label("Actions", systemImage: "ellipsis")
                    })
                }
            }
#endif
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro Max"))
        ChatView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "Macbook Pro 16"))
    }
}
