//
//  CommandIndicator.swift
//  infiChat
//
//  Created by Walter on 2023/8/21.
//

import SwiftUI

struct CommandIndicator: View {
    @EnvironmentObject var appState: AppState
    @State private var isSparkleVisible = true

    var command: Command? {
        if let command = appState.inlineCommand {
            return command
        } else if let command = appState.globalCommand {
            return command
        } else {
            return nil
        }
    }

    var hasCommand: Bool {
        hasInlineCommand || hasGlobalCommand
    }

    var hasInlineCommand: Bool {
        appState.inlineCommand != nil
    }

    var hasGlobalCommand: Bool {
        appState.globalCommand != nil
    }

    var showRemoveButton: Bool {
        hasInlineCommand || (hasGlobalCommand && appState.messages.isEmpty)
    }

    var body: some View {
        Menu {
            Button("About", systemImage: "info.circle", action: {
                appState.uniSheetView = AnyView(
                    AboutCommand()
                )
            })
            if showRemoveButton {
                Button("Remove", systemImage: "xmark.circle", action: {
                    if hasInlineCommand {
                        appState.inlineCommand = nil
                        appState.typingMessage = ""
                    } else {
                        appState.updateGlobalCommand(nil)
                    }
                    impactFeedback()
                })
            }
        } label: {
            HStack {
                if hasCommand {
                    HStack(spacing: 3) {
                        Text(command?.icon ?? "✨")
                        Text(command?.name ?? "").foregroundStyle(.action).lineLimit(1)
                        Text(hasInlineCommand ? "Inline" : "Default")
                            .frame(height: 14)
                            .padding(.horizontal, 4)
                            .font(.system(size: 10))
                            .background(.ultraThinMaterial)
                            .cornerRadius(7)
                            .foregroundStyle(.textSubdued)
                    }
                    .frame(height: 30)
                    .padding(.horizontal, 10)
                    .font(.system(size: 12))
                    .background(.ultraThinMaterial)
                    .opacity(isSparkleVisible ? 1 : 0.5)
                    .cornerRadius(15)
                    .transition(.scale(scale: 1.2))
                } else {
                    HStack(spacing: 3) {
                        Image("infiChat")
                            .foregroundStyle(.action)
                            .font(.system(size: 20))
                        Text("infiChat")
                            .foregroundStyle(.action)
                        Text("FreeStyle")
                            .frame(height: 14)
                            .padding(.horizontal, 4)
                            .font(.system(size: 10))
                            .background(.ultraThinMaterial)
                            .cornerRadius(7)
                            .foregroundStyle(.textSubdued)
                    }
                    .frame(height: 30)
                    .padding(.horizontal, 10)
                    .font(.system(size: 12))
                    .background(.ultraThinMaterial)
                    .opacity(isSparkleVisible ? 1 : 0.5)
                    .cornerRadius(15)
                    .transition(.scale(scale: 1.2))
                }
            }

            .onAppear {
                Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    withAnimation(.easeInOut(duration: 0.5)) {
                        if appState.isResponding { isSparkleVisible.toggle() } else {
                            isSparkleVisible = true
                        }
                    }
                }
            }
        }
    }
}
