//
//  ConversationsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/12.
//

import SwiftUI

struct ConversationItem: Equatable, Identifiable {
    var id: UUID
    var name: String
    var content: String
    var count: Int
    var created: String
}

struct ChatHistory: View {
    @EnvironmentObject var appState: AppState
    @State var conversations: [ConversationItem] = []
    @State var toDeletedConversationId: UUID?
    @State var isShowingDialog = false
    @Environment(\.presentationMode) var presentationMode

    func getConversations() {
        let fetchedConversations = appState.store.fetchStoredConversations()
        let conversationItems = fetchedConversations.map { conversation -> ConversationItem in
            let id = conversation.id ?? UUID()
            let created = dateFormat(conversation.created!)
            var name = "new conversation"
            var content = "No Content"
            var count = 0

            if var messages = conversation.messages?.allObjects as? [Message], !messages.isEmpty {
                messages.sort(by: { $0.created! < $1.created! })
                count = messages.count
                name = messages.first?.content ?? ""
                if messages.count > 1 {
                    content = messages[1].content ?? ""
                }
            }

            return ConversationItem(
                id: id, name: name, content: content, count: count, created: created
            )
        }

        conversations = conversationItems
    }

    func dateFormat(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        let dateString = dateFormatter.string(from: date)
        return dateString
    }

    private func closeSheet() {
        presentationMode.wrappedValue.dismiss()
    }

    func deleteConversation() {
        if let conversationId = toDeletedConversationId, let index = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations.remove(at: index)
            appState.store.deleteConversation(conversationId)
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                if !conversations.isEmpty {
                    List(conversations) { conversation in
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(conversation.name)
                                    .lineLimit(1)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(conversation.content)
                                        .lineLimit(2)

                                    Text(conversation.created)
                                }
                                .font(.system(size: 12))
                                .foregroundColor(Color("SecondaryFGColor"))
                            }
                            Spacer(minLength: 20)
                            Text(String(conversation.count)).frame(width: 50, height: 50)
                                .background(Color("MsgBGColor"))
                                .foregroundColor(Color("MsgTextColor"))
                                .cornerRadius(25)
                        }
                        .onTapGesture {
                            appState.setCoversation(conversation.id)
                            closeSheet()
                        }
                        .contextMenu {
                            Button {
                                toDeletedConversationId = conversation.id
                                isShowingDialog = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }

                } else {
                    Text("Empty")
                }
            }
            .confirmationDialog(
                "Sure?",
                isPresented: $isShowingDialog
            ) {
                Button("Yes", role: .destructive) {
                    deleteConversation()
                }
                Button("Cancel", role: .cancel) {
                    isShowingDialog = false
                }
            }
            .onAppear {
                getConversations()
            }
        }
        .navigationTitle("History")
        #if os(macOS)
            .frame(height: 400)
            .cornerRadius(tl: 15, tr: 15)
            .padding(30)
        #endif
    }
}

struct ConversationsView_Previews: PreviewProvider {
    static var previews: some View {
        ChatHistory().environmentObject(AppState())
    }
}
