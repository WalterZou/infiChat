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

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MessageList()

                PromptSearchPanel()
            }
            MessageEditorX()
            #if os(macOS)
                .popup(isPresented: Binding<Bool>(get: { appState.popupViewName != nil }, set: { _ in appState.popupViewName = nil })) {
                    switch appState.popupViewName {
                    case "Prompts":
                        Prompts().padding(.top, 40)
                    case "ChatHistory":
                        ChatHistory().padding(.top, 40)
                    case "Settings":
                        Settings().padding(.top, 40)
                    default:
                        EmptyView()
                    }
                } customize: {
                    $0.type(.floater())
                }
            #endif
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environmentObject(AppState())
    }
}
