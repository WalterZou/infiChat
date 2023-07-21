//
//  MessageItem.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import MarkdownView
import SwiftUI

#if os(iOS)
import UIKit
#endif
#if os(macOS)
import AppKit
#endif

struct MessageItem: View {
    @StateObject var message: Message
    @ObservedObject var chatData: ChatData

    var body: some View {
        VStack { // 控制消息的左右对齐
            VStack(alignment: .leading) {
                if self.showLoadingSpinner() {
                    LoadingSpinner()
                }

                if let content = message.content {
                    MarkdownView(text: content)
                        .textSelection(.enabled)
                        .foregroundColor(getForegroundColor())
                        .font(.system(size: 16))
                }

                if self.hasError() {
                    HStack {
                        Text(self.chatData.respondError ?? "")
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
            .background(self.getBackground())
            .contextMenu {
                if self.isAssitant() {
                    Button {
                        self.regenerateAssitantMessage()
                    } label: {
                        Label("Regenerate", systemImage: "arrow.counterclockwise")
                    }
                } else {
                    Button {
                        self.chatData.rewriteUserMessage(self.message)
                    } label: {
                        Label("Rewrite", systemImage: "square.and.pencil")
                    }
                }
#if os(iOS)
                Button {
                    let pasteBoard = UIPasteboard.general
                    pasteBoard.string = self.message.content
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
#elseif os(macOS)
                Button {
                    let pasteBoard = NSPasteboard.general
                    pasteBoard.clearContents()
                    pasteBoard.setString(self.message.content ?? "", forType: .string)
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
#endif
            }
        }
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity, alignment: self.getMessageAlignment())
    }

    private func showLoadingSpinner() -> Bool {
        if let respondingMessageId = chatData.respondingMessage?.id, let content = message.content {
            return message.id == respondingMessageId && content.isEmpty && chatData.isResponding
        } else { return false }
    }

    private func hasError() -> Bool {
        if let respondingMessageId = chatData.respondingMessage?.id, let respondError = chatData.respondError {
            return message.id == respondingMessageId && !respondError.isEmpty
        } else { return false }
    }

    private func isAssitant() -> Bool {
        return message.role == "assistant"
    }

    private func getForegroundColor() -> Color {
        return Color(isAssitant() ? "MsgTextColor" : "PrimaryBGTextColor")
    }

    private func getMessageAlignment() -> Alignment {
        return isAssitant() ? .leading : .trailing
    }

    private func getBackground() -> RoundedCorners {
        let color = Color(isAssitant() ? "MsgBGColor" : "PrimaryColor")
        let tr = isAssitant() ? 10 : 0
        let tl = isAssitant() ? 0 : 10
        return RoundedCorners(color: color, tl: CGFloat(tl), tr: CGFloat(tr), bl: 10, br: 10)
    }

    private func regenerateAssitantMessage() {
        Task {
            await self.chatData.regenerateAssitantMessage(self.message)
        }
    }

    
}
