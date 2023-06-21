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
                ScrollViewReader { scroll in
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(messages) { message in
                                MessageView(message: message)
                                    .id(message.id)
                            }
                        }
                        Text("  ")
                            .padding(.vertical, 20)
                            .id("BottomAnchor")
                    }
                    .background(Color("DefaultBGColor"))
                    .onChange(of: messages.last?.content) { _ in
                        withAnimation {
                            scroll.scrollTo("BottomAnchor")
                        }
                    }
                }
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
