//
//  FeaturedCommandItemswift
//  infiChat
//
//  Created by Walter on 2023/8/7.
//

import SwiftUI

struct FeaturedCommandItem: View {
    @EnvironmentObject var appState: AppState
    @State var command: FeaturedCommand
    @State var imported = false
    var body: some View {
        HStack(spacing: 0) {
            VStack {
                Text(command.icon).font(.system(size: 24))
            }
            .frame(width: 40)
            VStack(alignment: .leading) {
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
        .padding(.vertical, 10)
        #if os(macOS)
            .padding(10)
            .background(.backgroundNeutral)
            .cornerRadius(5)
        #endif
    }

    func importCommand() {
        let newCommand = appState.store.newCommand(name: command.name, content: command.content, icon: command.icon)
        appState.commands.insert(newCommand, at: 0)
        imported = true
    }
}
