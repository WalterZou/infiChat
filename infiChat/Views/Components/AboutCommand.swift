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
                        Text("In a chat, you can set a default command that will be used as the system message along with context messages. ")
                        Text("The number of context messages can be configured in \"Settings-Chat-Memory\". ")
                        Text("Only when the chat is empty, the default command can be removed by double tap.")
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
                        Text("You can also use the @ symbol to use the command inline the message. When used inline, the request will not include the context message. ")
                        Text("The priority of inline command is higher than that of default command.")
                        Text("You can remove inline command by double tap.")

                    } header: {
                        HStack {
                            Label("Inline Command", systemImage: "at").foregroundStyle(.action)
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
        .presentationDetents([.medium])
    }
}

#Preview {
    AboutCommand()
}
