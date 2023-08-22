//
//  CommandIndicator.swift
//  infiChat
//
//  Created by Walter on 2023/8/21.
//

import SwiftUI

struct CommandIndicator: View {
    @EnvironmentObject var appState: AppState
    @State var command: Command
    @State var isInlineCommand: Bool = false
    @State var isReactive: Bool = false
    @State private var isSparkleVisible = true

    var body: some View {
        HStack(spacing: 3) {
            HStack(spacing: 3) {
                Text(command.icon ?? "✨")
                Text(command.name ?? "")
                Text(isInlineCommand ? "Inline" : "Global")
                    .padding(.horizontal, 3)
                    .padding(.vertical, 1)
                    .font(.system(size: 10))
                    .background(.action)
                    .cornerRadius(2)
                    .foregroundStyle(.white)
            }
            .onTapGesture {
                appState.uniSheetView = AnyView(
                    AboutCommand()
                )
            }
            if isInlineCommand,!appState.isResponding {
                Image(systemName: "xmark")
                    .foregroundColor(.textSubdued)
                    .padding(.leading, 2)
                    .font(.system(size: 10))
                    .onTapGesture {
                        guard isReactive else { return }
                        withAnimation(.easeInOut(duration: 0.5)) {
                            appState.selectedCommand = nil
                            appState.typingMessage = ""
                        }
                    }
            }
        }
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
