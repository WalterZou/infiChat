//
//  AboutCommand.swift
//  infiChat
//
//  Created by Walter on 2023/8/21.
//

import SwiftUI

struct AboutCommand: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                    PopupHeader(title: "About AI Command", showCloseButton: true, extra: { EmptyView() })
                #endif
                Form {
                    Section {
                        Text("Chat without integration with AI commands.")
                        #if os(macOS)
                            Text("You can search AI commands by type / in input box. \nClick or Enter↵ to use inline, Doubble-click or Tab⇥ to create a new chat with it as default command.")
                        #else
                            Text("You can search AI commands by type / in input box. \nTap to use inline, Doubble-tap to create a new chat with it as default command.")
                        #endif
                    } header: {
                        HStack {
                            Label("Chat in FreeStyle", systemImage: "leaf").foregroundStyle(.action)
                            Spacer()
                            if appState.inlineCommand == nil && appState.globalCommand == nil {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(.action)
                            }
                        }
                    }

                    Section {
                        Text("You can set a default AI command when creating a chat, which will be effective in every message you send.")
                        Text("The chat will include context messages based on the number you set in “Settings-Chat-Context Messages”.")
                        Text("You can remove the default command, only when the chat is empty.")
                    } header: {
                        HStack {
                            Label("Chat with Default Command", systemImage: "star.bubble").foregroundStyle(.action)
                            Spacer()
                            if appState.inlineCommand == nil && appState.globalCommand != nil {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(.action)
                            }
                        }
                        #if os(macOS)
                        .padding(.top, 10)
                        #endif
                    }

                    Section {
                        Text("You can use AI Commands inline in your message.")
                        Text("This command will only apply to the current message and will not include any context message. The default command will not be effective. ")

                    } header: {
                        HStack {
                            Label("Chat with Inline Command", systemImage: "square.split.diagonal").foregroundStyle(.action)
                            Spacer()
                            if appState.inlineCommand != nil {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(.action)
                            }
                        }
                        #if os(macOS)
                        .padding(.top, 10)
                        #endif
                    }
                }

                .foregroundStyle(.textSubdued)
                #if os(macOS)
                    .font(.system(size: 14))
                    .padding(20)
                    .background(.ultraThinMaterial)
                #endif
            }
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("About AI Commands").fontWeight(.bold)
                }

                ToolbarItem(placement: .confirmationAction) {
                    SheetDismissButton()
                }
            }
            #endif
        }
    }
}

#Preview {
    AboutCommand()
}
