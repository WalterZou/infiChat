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
    var command: Command
    var isInlineCommand: Bool = false
    var isReactive: Bool = false

    var showRemoveButton: Bool {
        !(!isInlineCommand && !appState.messages.isEmpty)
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
                    if isInlineCommand {
                        appState.inlineCommand = nil
                        appState.typingMessage = ""
                    } else {
                        appState.updateGlobalCommand(nil)
                    }
                    impactFeedback()
                })
            }
        } label: {
            HStack(spacing: 3) {
                Text(command.icon ?? "✨")
                Text(command.name ?? "").foregroundStyle(.action)
                if isInlineCommand {
                    Text("INLINE")
                        .frame(height: 14)
                        .padding(.horizontal, 4)
                        .font(.system(size: 10))
                        .background(.ultraThinMaterial)
                        .cornerRadius(7)
                        .foregroundStyle(.textSubdued)
                        .opacity(0.8)
                }
            }
//            .onTapGesture(count: 2) {
//                if isInlineCommand {
//                    appState.inlineCommand = nil
//                    appState.typingMessage = ""
//                } else {
//                    appState.createNewConversation(command: nil)
//                }
//                impactFeedback()
//            }
//            .onTapGesture {
//                appState.uniSheetView = AnyView(
//                    AboutCommand()
//                )
//            }
            .frame(height: 30)
            .padding(.horizontal, 10)
            .font(.system(size: 12))
            .background(.ultraThinMaterial)
            .opacity(isSparkleVisible ? 1 : 0.5)
            .cornerRadius(15)
            .transition(.push(from: .bottom))
            .onAppear {
                guard isReactive else { return }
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
