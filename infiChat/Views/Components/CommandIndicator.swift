//
//  CommandIndicator.swift
//  infiChat
//
//  Created by Walter on 2023/8/18.
//

import SwiftUI

struct CommandIndicator: View {
    @EnvironmentObject var appState: AppState
    @State private var isSparkleVisible = true

    var hasInlineCommand: Bool {
        withAnimation(.easeInOut) {
            appState.selectedCommand != nil
        }
    }

    var body: some View {
        HStack {
            if hasInlineCommand, let command = appState.selectedCommand {
                HStack(spacing: 3) {
                    Text(command.icon ?? "✨")
                    Text(command.name ?? "")
                    Image(systemName: "xmark")
                        .foregroundColor(.textSubdued)
                        .padding(.leading, 2)
                        .font(.system(size: 10))
                }
                .frame(height: 30)
                .padding(.horizontal, 10)
                .font(.system(size: 12))
                .background(.ultraThinMaterial)
                .cornerRadius(15)
                .transition(.push(from: .bottom))
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 1)) {
                        appState.selectedCommand = nil
                        appState.typingMessage = ""
                    }
                }
            }
            if let command = appState.conversation?.command, !hasInlineCommand {
                HStack(spacing: 3) {
                    Text(command.icon ?? "✨")
                    Text(command.name ?? "")

                    Image(systemName: "sparkle")
                        .foregroundColor(.action)
                        .padding(.leading, 2)
                        .opacity(isSparkleVisible ? 1 : 0.5)
                        .onAppear {
                            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    if appState.isResponding { isSparkleVisible.toggle() } else {
                                        isSparkleVisible = true
                                    }
                                }
                            }
                        }
                }
                .opacity(hasInlineCommand ? 0.5 : 1)
                .frame(height: 30)
                .padding(.horizontal, 10)
                .font(.system(size: 12))
                .background(.ultraThinMaterial)
                .cornerRadius(15)
                .transition(.push(from: .top))
                .onTapGesture {}
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 5)
    }
}

#Preview {
    CommandIndicator()
}
