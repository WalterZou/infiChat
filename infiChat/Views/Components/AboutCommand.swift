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
                        Text("You can set a default AI command when creating a chat, which will be effective in every message you send.")
                        Text("The chat will include contextual information based on the number you set in “Settings-Chat-Memory”.")
                        Text("Only when the chat is empty, the default command can be removed by double-clicking.")
                    } header: {
                        HStack {
                            Label("Default Command", systemImage: "star.bubble").foregroundStyle(.action)
                            Spacer()
                            if let command = appState.conversation?.command {
                                CommandIndicator(command: command, isInlineCommand: false)
                            }
                        }
                    }
                    #if os(macOS)
                    .padding(.bottom, 20)
                    #endif
                    Section {
                        Text("You can search AI commands by / and use inline in your message. This command will only apply to the current message and will not include any contextual information. The default command will not be effective. ")
                        Text("You can remove the inline command by double-clicking on it or directly deleting the @ in the message input box.")

                    } header: {
                        HStack {
                            Label("Inline Command", systemImage: "square.split.diagonal").foregroundStyle(.action)
                            Spacer()
                            if let command = appState.inlineCommand {
                                CommandIndicator(command: command, isInlineCommand: true)
                            }
                        }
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
                    Text("About AI Command").fontWeight(.bold)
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
