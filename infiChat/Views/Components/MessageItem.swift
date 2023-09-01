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
    @State var copyFinished = false

    private var showBlinkCursor: Bool {
        if let respondingMessageId = appState.respondingMessage?.id, let content = message.content {
            return message.id == respondingMessageId && content.isEmpty && appState.isResponding
        } else {
            return false
        }
    }

    private var hasError: Bool {
        if let respondingMessageId = appState.respondingMessage?.id {
            return message.id == respondingMessageId && !appState.respondError.isEmpty
        } else {
            return false
        }
    }

    private var isAssistant: Bool {
        message.role == "assistant"
    }

    private var foregroundColor: Color {
        isAssistant ? .textBase : .white
    }

    private var backgroundColor: Color {
        isAssistant ? .backgroundSecondary : .action
    }

    private var messageAlignment: Alignment {
        isAssistant ? .leading : .trailing
    }

    var body: some View {
        if let content = message.content,!content.isEmpty || hasError || showBlinkCursor {
            VStack(spacing: 0) {
                VStack { // 控制消息的左右对齐
                    VStack(alignment: .leading) {
                        if showBlinkCursor {
                            BlinkingCursor()
                        }

                        if !content.isEmpty {
                            if isAssistant && isMarkdown(content) {
                                MarkdownView(text: content)
                                    .foregroundColor(foregroundColor)
                                    .contentTransition(.interpolate)
                                #if os(macOS)
                                    .font(.system(size: 14), for: .body)

                                #endif
                            } else {
                                Text(content)
                                    .foregroundColor(foregroundColor)
                                #if os(macOS)
                                    .font(.system(size: 14))
                                #endif
                            }
                        }

                        if hasError {
                            HStack {
                                Text("[OpenaAI] \(appState.respondError)")
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 14))
                            }
                            .foregroundColor(.red)
                            .onTapGesture {
                                regenerateAssitantMessage()
                            }
                        }
                    }
                    .padding(10)
                    .background(backgroundColor)
                    .textSelection(.enabled)
                    .cornerRadius(tl: 10, tr: 10, bl: isAssistant ? 3 : 10, br: isAssistant ? 10 : 3)
                    #if os(iOS)
                        .contextMenu {
                            if isAssistant {
                                Button {
                                    regenerateAssitantMessage()
                                } label: {
                                    Label("Regenerate", systemImage: "arrow.counterclockwise")
                                }
                            } else {
                                Button {
                                    appState.rewriteUserMessage(message)
                                } label: {
                                    Label("Re-edit", systemImage: "square.and.pencil")
                                }
                            }

                            Button {
                                setPasteboardString(message.content ?? "")
                            } label: {
                                Label("Copy", systemImage: "doc.on.doc")
                            }
                        }
                    #endif
                }
                .padding(.horizontal, 15)
                .frame(maxWidth: .infinity, alignment: messageAlignment)
                #if os(macOS)
                    if !showBlinkCursor() {
                        HStack {
                            if isAssitant() {
                                Button {
                                    regenerateAssitantMessage()
                                } label: {
                                    Label("Regenerate", systemImage: "arrow.counterclockwise")
                                }.buttonStyle(.plain)
                            } else {
                                Button {
                                    appState.rewriteUserMessage(message)
                                } label: {
                                    Label("Edit", systemImage: "square.and.pencil")
                                }.buttonStyle(.plain)
                            }

                            Button {
                                doCopy()
                            } label: {
                                Label(title: { Text("Copy") }, icon: {
                                    Image(systemName: copyFinished ? "checkmark.rectangle.portrait.fill" : "list.clipboard")
                                })
                            }.buttonStyle(.plain)
                        }
                        .font(.system(size: 10))
                        .padding(.horizontal, 15)
                        .padding(.top, 5)
                        .foregroundColor(.textSubdued)
                        .frame(maxWidth: .infinity, alignment: messageAlignment)
                    }
                #endif
            }
        }
    }

    private func regenerateAssitantMessage() {
        Task {
            await appState.regenerateAssitantMessage(message)
        }
    }

    private func doCopy() {
        setPasteboardString(message.content ?? "")
        withAnimation {
            copyFinished = true
        }
    }

    private func isMarkdown(_ text: String) -> Bool {
        // Markdown 标题

        let headers = "(\\A|\\n)#+\\s.*|(\\A|\\n)#{1,6}\\s.*"

        // Markdown 列表

        let lists = "(\\A|\\n)\\s*[*-+]\\s+.*|(\\A|\\n)\\d+\\..*"

        // Markdown 引用

        let blockquote = "(\\A|\\n)>\\s+.*"

        // Markdown 代码块

        let code = "(\\A|\\n)`{3}[^`]*`{3}(\\z|\\n)|(\\A|\\n)`[^`]*`(\\z|\\n)"

        // Markdown 粗体和斜体

        let boldItalic = "\\*{2}[^*]*?\\*{2}|\\*{1}[^*]*?\\*{1}"

        // Markdown 链接

        let links = "!?\\[[^\\]]*?\\]\\([^\\)]*?\\)"

        // Markdown 分割线

        let horizRule = "(\\A|\\n)-{3,}|(\\A|\\n)={3,}|(\\A|\\n)_{3,}(\\z|\\n)"

        let markdownRegex = "(" + [headers, lists, blockquote, code, boldItalic, links, horizRule].joined(separator: "|") + ")"

        let matches = text.range(of: markdownRegex, options: .regularExpression) != nil

        return matches
    }
}
