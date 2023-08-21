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
        VStack(spacing: 0) {
            Text("About AI Command").fontWeight(.bold).padding(.vertical, 15)
            Form {
                Section {
                    if let command = appState.conversation?.command {
                        CommandIndicator(command: command, isInlineCommand: false)
                    }
                    Text("In a chat, you can set a default command that will be used as the system message along with context messages.The number of context messages can be configured in \"Settings-Chat-Memory\". ")
                } header: {
                    Label("Default Mode", systemImage: "star.bubble").foregroundStyle(.action)
                }
                Section {
                    if let command = appState.selectedCommand {
                        CommandIndicator(command: command, isInlineCommand: true)
                    }
                    Text("You can also use the @ symbol to use the command inline the message. When used inline, it will not include the context message. The priority of inline commands is higher than that of default commands.")

                } header: {
                    Label("Inline Mode", systemImage: "at").foregroundStyle(.action)
                }
            }
            .foregroundStyle(.textSubdued)
        }
        .frame(maxWidth: .infinity)
        .presentationDetents([.medium])
    }
}

#Preview {
    AboutCommand()
}
