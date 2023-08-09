//
//  ConversationsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/12.
//

import SwiftUI

struct ChatHistory: View {
    @EnvironmentObject var appState: AppState
    @State var toDeletedConversationId: UUID?
    @State var isShowingDialog = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                PopupHeader(title: "History") { EmptyView() }
                #endif
                if !appState.conversations.isEmpty {
                    List {
                        ForEach(appState.conversations) { conversation in
                            ConversationItem(conversation: conversation)
                                .onTapGesture {
                                    appState.setCoversation(conversation.id)
                                    dismiss()
                                    appState.popupViewName = nil
                                }

                                .contextMenu {
                                    Button {
                                        if let id = conversation.id {
                                            deleteConversation(id)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                        .onDelete { offsets in
                            let indices = Array(offsets)
                            let deletedConversations = indices.map { appState.conversations[$0] }

                            for conversation in deletedConversations {
                                if let id = conversation.id {
                                    deleteConversation(id)
                                }
                            }
                        }
                    }
                } else {
                    Spacer()
                    Text("No Chat History")
                    Spacer()
                }
            }

            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("History").fontWeight(.bold)
                }
            }
            #endif
            .onAppear {
                getConversations()
            }
        }
        #if os(macOS)
        .background(.ultraThinMaterial)
        .cornerRadius(tl: 15, tr: 15)
        #endif
    }

    func getConversations() {
        appState.conversations = appState.store.fetchStoredConversations()
    }

    func deleteConversation(_ id: UUID) {
        let isDeleteSelectedConversation = appState.conversation?.id == id
        if let index = appState.conversations.firstIndex(where: { $0.id == id }) {
            appState.conversations.remove(at: index)
            appState.store.deleteConversation(id)
            if isDeleteSelectedConversation {
                appState.setCoversation()
            }
        }
    }
}
