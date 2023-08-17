//
//  CommandItem.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct CommandItem: View {
    @State var command: Command
    var body: some View {
        HStack {
            Text(command.icon ?? "✨").frame(width: 40, height: 40).font(.system(size: 32))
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
                    Text(command.prompt!)
                        .lineLimit(2)
                }
                .font(.system(size: 14))
                .foregroundStyle(.textSubdued)
            }
            .padding(.vertical, 10)
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.textSubdued)
                .padding(.leading, 10)
        }
        .contentShape(Rectangle())
        #if os(macOS)
            .padding(10)
            .background(.backgroundSecondary)
            .cornerRadius(5)
        #endif
    }
}
