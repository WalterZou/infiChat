//
//  CommandItem.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct CommandItem: View {
    @EnvironmentObject var appState: AppState
    @State var command: Command? = nil
    @State var featuredCommand: FeaturedCommand? = nil
    @State var imported = false
    var body: some View {
        HStack {
            if let command = command {
                Text(command.icon ?? "✨").frame(width: 40).font(.system(size: 24))
                VStack(alignment: .leading) {
                    HStack {
                        Text(command.name ?? "")
                        Spacer()
                    }
                    HStack {
                        Rectangle()
                            .frame(width: 4)
                            .foregroundColor(.borderNeutral)
                            .frame(height: 32)
                        Text(command.content ?? "")
                            .lineLimit(2)
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(.textSubdued)
                }
                Image(systemName: "line.3.horizontal")
                    .foregroundColor(.textSubdued)
                    .padding(.leading, 10)
            }
            if let command = featuredCommand {
                VStack {
                    Text(command.icon).font(.system(size: 24))
                }
                .frame(width: 40)
                VStack(alignment: .leading, spacing: 5) {
                    Text(command.name)
                    Text(command.desc)
                        .lineLimit(3)
                        .foregroundColor(.textSubdued)
                        .font(.system(size: 12))
                }
                Spacer()
                Button(action: {
                    importCommand()
                }, label: {
                    Image(systemName: imported ? "checkmark.circle.fill" : "plus.circle")
                        .foregroundColor(.textSubdued)

                })
                .buttonStyle(.plain)
                .disabled(imported)
            }
        }
        .contentShape(Rectangle())
        #if os(macOS)
            .padding(10)
            .background(.backgroundSecondary)
            .cornerRadius(5)
        #endif
    }

    func importCommand() {
        if let command = featuredCommand {
            let newCommand = appState.store.newCommand(name: command.name, content: command.content, icon: command.icon)
            appState.commands.insert(newCommand, at: 0)
            imported = true
        }
    }
}
