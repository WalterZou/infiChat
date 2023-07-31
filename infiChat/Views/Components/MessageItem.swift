//
//  MessageItem.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import MarkdownView
import SwiftUI

struct MessageItem: View {
    @StateObject var message: Message
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack { // 控制消息的左右对齐
            VStack(alignment: .leading) {
                if self.showLoadingSpinner() {
                    LoadingSpinner()
                }

                if let content = message.content,!content.isEmpty {
                    if isAssitant() {
                        MarkdownView(text: content)
                        #if os(macOS)
                            .font(.system(size: 14), for: .body)
                        #endif
                    } else {
                        Text(content)
                        #if os(macOS)
                            .font(.system(size: 14))
                        #endif
                    }
                }

                if self.hasError() {
                    HStack {
                        Text(self.appState.respondError ?? "")
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14))
                    }
                    .foregroundColor(.red)
                    .onTapGesture {
                        self.regenerateAssitantMessage()
                    }
                }
            }
            .padding(10)
            .background(getBackgroundColor())
            .textSelection(.enabled)
            .foregroundColor(getForegroundColor())
            .cornerRadius(tl: isAssitant() ? 0 : 10, tr: isAssitant() ? 10 : 0, bl: 10, br: 10)
            .contextMenu {
                if self.isAssitant() {
                    Button {
                        self.regenerateAssitantMessage()
                    } label: {
                        Label("Regenerate", systemImage: "arrow.counterclockwise")
                    }
                } else {
                    Button {
                        self.appState.rewriteUserMessage(self.message)
                    } label: {
                        Label("Rewrite", systemImage: "square.and.pencil")
                    }
                }

                Button {
                    setPasteboardString(self.message.content ?? "")
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
            }
        }
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity, alignment: self.getMessageAlignment())
    }

    private func showLoadingSpinner() -> Bool {
        if let respondingMessageId = appState.respondingMessage?.id, let content = message.content {
            return message.id == respondingMessageId && content.isEmpty && appState.isResponding
        } else { return false }
    }

    private func hasError() -> Bool {
        if let respondingMessageId = appState.respondingMessage?.id, let respondError = appState.respondError {
            return message.id == respondingMessageId && !respondError.isEmpty
        } else { return false }
    }

    private func isAssitant() -> Bool {
        return message.role == "assistant"
    }

    private func getForegroundColor() -> Color {
        return isAssitant() ? Color(.msgText) : Color(.white)
    }

    private func getBackgroundColor() -> Color {
        return isAssitant() ? Color(.msgBG) : Color(.accent)
    }

    private func getMessageAlignment() -> Alignment {
        return isAssitant() ? .leading : .trailing
    }

    private func regenerateAssitantMessage() {
        Task {
            await self.appState.regenerateAssitantMessage(self.message)
        }
    }
}
