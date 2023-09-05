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
    @State private var indicatorWidth: CGFloat = 0
    @State private var indicatorHeigth: CGFloat = 0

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
        withAnimation(.easeInOut) {
            hasInlineCommand || hasGlobalCommand
        }
    }

    var hasInlineCommand: Bool {
        withAnimation(.easeInOut) {
            appState.inlineCommand != nil
        }
    }

    var hasGlobalCommand: Bool {
        withAnimation(.easeInOut) {
            appState.globalCommand != nil
        }
    }

    var showRemoveButton: Bool {
        hasInlineCommand || (hasGlobalCommand && appState.messages.isEmpty)
    }

    var animating: Bool {
        withAnimation(.easeInOut) {
            appState.isResponding && hasCommand
        }
    }

    var body: some View {
        ZStack {
            HStack {
                if hasInlineCommand {
                    HStack(spacing: 3) {
                        Text(command?.icon ?? "✨")
                            .font(.system(size: 12))

                        Text(command?.name ?? "")
                            .foregroundStyle(.action)

                        Text("Inline")
                            .padding(.horizontal, 4)
                            .font(.system(size: 10))
                            .foregroundStyle(.textSubdued)
                            .fixedSize()
                    }
                    .transition(.move(edge: .top).combined(with: .scale))
                } else if hasGlobalCommand {
                    HStack(spacing: 3) {
                        Text(command?.icon ?? "✨")
                            .font(.system(size: 12))

                        Text(command?.name ?? "")
                            .foregroundStyle(.action)

                        Text("Default")
                            .padding(.horizontal, 4)
                            .font(.system(size: 10))
                            .foregroundStyle(.textSubdued)
                            .fixedSize()
                    }
                    .transition(.move(edge: .bottom).combined(with: .scale))
                } else {
                    HStack(spacing: 3) {
                        Image("infiChat")
                            .font(.system(size: 20))

                        Text("infiChat")

                        Text("FreeStyle")
                            .padding(.horizontal, 4)
                            .font(.system(size: 10))
                            .foregroundStyle(.textSubdued)
                            .fixedSize()
                    }
                    .transition(.move(edge: .bottom).combined(with: .scale))
                }
            }
            .padding(10)
            .font(.system(size: 14))
            .background(.ultraThinMaterial)
            .foregroundStyle(.action)
            .opacity(isSparkleVisible ? 1 : 0.5)
            .cornerRadius(indicatorWidth / 2)
            .padding(5)
            .readSize(onChange: { size in
                indicatorWidth = size.width
                indicatorHeigth = size.height
            })
            .onAppear {
                Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    withAnimation(.easeInOut(duration: 0.5)) {
                        if animating { isSparkleVisible.toggle() } else {
                            isSparkleVisible = true
                        }
                    }
                }
            }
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
                Rectangle().opacity(0)
            }
            .frame(width: indicatorWidth, height: indicatorHeigth)
            .menuStyle(.borderlessButton)
            .opacity(0.08)
        }
    }
}
