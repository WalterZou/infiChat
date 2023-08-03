//
//  ConversationsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/12.
//

import SwiftUI

struct ChatHistory: View {
    @EnvironmentObject var appState: AppState
    @State var conversations: [Conversation] = []
    @State var toDeletedConversationId: UUID?
    @State var isShowingDialog = false
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationStack {
            VStack {
                #if os(macOS)
                    PopupHeader(title: "Prompts") { EmptyView() }
                #endif
                if !conversations.isEmpty {
                    List(conversations) { conversation in
                        ConversationItem(conversation: conversation)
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
                "Sure to delete?",
                isPresented: $isShowingDialog
            ) {
                Button("Yes", role: .destructive) {
                    deleteConversation()
                }
                Button("Cancel", role: .cancel) {
                    isShowingDialog = false
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("History")
                }
            }
            .onAppear {
                getConversations()
            }
        }
    }

    func getConversations() {
        conversations = appState.store.fetchStoredConversations()
    }

    private func closeSheet() {
        presentationMode.wrappedValue.dismiss()
    }

    func deleteConversation() {
        let isDeleteSelectedConversation = appState.conversation?.id == toDeletedConversationId
        if let conversationId = toDeletedConversationId, let index = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations.remove(at: index)
            appState.store.deleteConversation(conversationId)
            if isDeleteSelectedConversation {
                appState.setCoversation()
            }
        }
    }
}

struct ConversationsView_Previews: PreviewProvider {
    static var previews: some View {
        ChatHistory().environmentObject(AppState())
    }
}
