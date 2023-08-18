//
//  NavigationToolbar.swift
//  infiChat
//
//  Created by Walter on 2023/8/18.
//

import SwiftUI

struct NavigationToolbar: View {
    @EnvironmentObject var appState: AppState
    var globalCommandIsActive: Bool {
        withAnimation {
            appState.selectedCommand == nil
        }
    }

    var body: some View {
        HStack {
            if let command = appState.conversation?.command {
                HStack(spacing: 3) {
                    Text(command.icon ?? "✨")
                    Text(command.name ?? "")
                    Image(systemName: "circlebadge.2.fill")
                        .foregroundColor(globalCommandIsActive ? .action : .textSubdued)
                        .padding(.leading, 5)
                    if globalCommandIsActive {
                        Text("Active").foregroundStyle(.action)
                    }
                }
                .frame(height: 40)
                .padding(.horizontal, 10)
                .font(.system(size: 12))
                .background(.ultraThinMaterial)
                .cornerRadius(10)
                .onTapGesture {
                    appState.uniSheetView = AnyView(
                        VStack(spacing: 0) {
                            Text("About Command Mode").fontWeight(.bold).padding(.vertical, 15)
                            Form {
                                Section {
                                    Text("In this mode, you can chat with commands without attaching context messages.")

                                } header: {
                                    Label("Contextless Mode", systemImage: "circlebadge.2").foregroundStyle(.action)
                                }

                                Section {
                                    Text("In this mode, you can chat with commands and attach the number of context messages you have set in Settings.")
                                } header: {
                                    Label("Contextual Mode", systemImage: "circlebadge.2.fill").foregroundStyle(.action)
                                }

                                Section {
                                    Text("Long-press the Mode name to switch modes.\nWhen you switch to Contextual mode, a new chat will be created.")
                                } header: {
                                    Label("How to switch mode", systemImage: "questionmark.circle").foregroundStyle(.action)
                                }
                            }
                            .foregroundStyle(.textSubdued)
                        }
                        .frame(maxWidth: .infinity)
                        .presentationDetents([.medium])
                    )
                }
            }
            Spacer()
            NavigationMenu()
                .padding(5)
                .font(.system(size: 12))
                .background(.ultraThinMaterial)
                .cornerRadius(10)
        }
        .padding(.horizontal, 15)
    }
}

#Preview {
    NavigationToolbar()
}
