//
//  MessageItem.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import Foundation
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
                    if isAssitant() && isMarkdown(content) {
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

    private func isMarkdown(_ text: String) -> Bool {
        // Markdown 标题
        let headers = "#+\\s.*|#{1,6}\\s.*"

        // Markdown 列表
        let lists = "^\\s*[*-+]\\s+.*|\\d+\\..*"

        // Markdown 引用
        let blockquote = "^>\\s+.*"

        // Markdown 代码块
        let code = "^`{3}[^`]*`{3}$|`[^`]*`"

        // Markdown 粗体和斜体
        let boldItalic = "\\*{2}[^*]*\\*{2}|\\*{1}[^*]*\\*{1}"

        // Markdown 链接
        let links = "!?\\[[^\\]]*\\]\\([^\\)]*\\)"

        // Markdown 分割线
        let horizRule = "^-{3,}|^{3,}|_{3,}$"

        let markdownRegex = [headers, lists, blockquote, code, boldItalic, links, horizRule].joined(separator: "|")

        let matches = text.range(of: markdownRegex, options: .regularExpression) != nil

        return matches
    }
}
