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
            HStack {
                Text(command.icon ?? "✨")
                Text(command.name ?? "")
            }
            .onTapGesture {
                appState.uniSheetView = AnyView(
                    AboutCommand()
                )
            }
            Image(systemName: isInlineCommand ? "xmark" : "sparkle")
                .foregroundColor(isInlineCommand ? .textSubdued : .action)
                .padding(.leading, 2)
                .font(.system(size: 10))
                .onTapGesture {
                    guard isInlineCommand, isReactive else { return }
                    withAnimation(.easeInOut(duration: 0.5)) {
                        appState.selectedCommand = nil
                        appState.typingMessage = ""
                    }
                }
        }
        .frame(height: 30)
        .padding(.horizontal, 10)
        .font(.system(size: 12))
        .background(.ultraThinMaterial)
        .cornerRadius(15)
        .transition(.push(from: .bottom))
        .onAppear {
            guard !isInlineCommand, isReactive else { return }
            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.5)) {
                    if appState.isResponding { isSparkleVisible.toggle() } else {
                        isSparkleVisible = true
                    }
                }
            }
        }
    }
}
