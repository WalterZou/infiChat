//
//  AgentIndicator.swift
//  infiChat
//
//  Created by Walter on 2023/8/21.
//

import SwiftUI

struct AgentIndicator: View {
    @EnvironmentObject var appState: AppState
    @State private var indicatorWidth: CGFloat = 0
    @State private var indicatorHeigth: CGFloat = 0

    var agent: Agent? {
        if let agent = appState.inlineAgent {
            return agent
        } else if let agent = appState.globalAgent {
            return agent
        } else {
            return nil
        }
    }

    var hasAgent: Bool {
        withAnimation(.easeInOut) {
            hasInlineAgent || hasGlobalAgent
        }
    }

    var hasInlineAgent: Bool {
        withAnimation(.easeInOut) {
            appState.inlineAgent != nil
        }
    }

    var hasGlobalAgent: Bool {
        withAnimation(.easeInOut) {
            appState.globalAgent != nil
        }
    }

    var showRemoveButton: Bool {
        hasInlineAgent || (hasGlobalAgent && appState.messages.isEmpty)
    }

    var animating: Bool {
        withAnimation(.easeInOut) {
            appState.isResponding && hasAgent
        }
    }

    var body: some View {
        ZStack {
            HStack {
                if hasInlineAgent {
                    HStack(spacing: 3) {
                        Text(agent?.icon ?? "✨")
                            .font(.system(size: 12))

                        Text(agent?.name ?? "")
                            .foregroundStyle(.action)

                        Text("Inline")
                            .padding(.horizontal, 4)
                            .font(.system(size: 10))
                            .foregroundStyle(.textSubdued)
                            .fixedSize()
                    }
                    .transition(.move(edge: .top).combined(with: .scale))
                } else if hasGlobalAgent {
                    HStack(spacing: 3) {
                        Text(agent?.icon ?? "✨")
                            .font(.system(size: 12))

                        Text(agent?.name ?? "")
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
                if appState.isResponding {
                    LoadingSpinner()
                }
            }
            .padding(10)
            .font(.system(size: 14))
            .background(.black.opacity(0.9))
            .foregroundStyle(.action)
            .cornerRadius(indicatorWidth / 2)
            .padding(5)
            .readSize(onChange: { size in
                indicatorWidth = size.width
                indicatorHeigth = size.height
            })
            Menu {
                Section("AI Agent") {
                    Button("About", systemImage: "info.circle", action: {
                        appState.uniSheetView = AnyView(
                            AboutAgent()
                        )
                    })
                    if showRemoveButton {
                        Button("Remove", systemImage: "xmark.circle", action: {
                            if hasInlineAgent {
                                appState.inlineAgent = nil
                                appState.typingMessage = ""
                            } else {
                                appState.updateGlobalAgent(nil)
                            }
                            impactFeedback()
                        })
                    }
                    Button(action: {
                        appState.uniSheetView = AnyView(Agents())
                    }) {
                        Label("More Agents", systemImage: "sparkles.rectangle.stack")
                    }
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
