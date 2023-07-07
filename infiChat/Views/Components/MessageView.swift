//
//  MessageView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import MarkdownUI
import SwiftUI

#if os(iOS)
import UIKit
#endif
#if os(macOS)
import AppKit
#endif

struct MessageView: View {
    @ObservedObject var message: Message
    @ObservedObject var chatData: ChatData

    var body: some View {
        VStack { // 控制消息的左右对齐
            VStack(alignment: .leading) {
                if self.showLoadingSpinner() {
                    LoadingSpinner()
                }

                if let content = message.content {
                    Markdown(content)
                        .markdownTextStyle {
                            ForegroundColor(getForegroundColor())
                            FontSize(16)
                        }
                        .textSelection(.enabled)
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

    struct RoundedCorners: View {
        var color: Color = .blue
        var tl: CGFloat = 0.0
        var tr: CGFloat = 0.0
        var bl: CGFloat = 0.0
        var br: CGFloat = 0.0

        var body: some View {
            GeometryReader { geometry in
                Path { path in
                    let w = geometry.size.width
                    let h = geometry.size.height

                    let tr = min(min(self.tr, h / 2), w / 2)
                    let tl = min(min(self.tl, h / 2), w / 2)
                    let bl = min(min(self.bl, h / 2), w / 2)
                    let br = min(min(self.br, h / 2), w / 2)

                    path.move(to: CGPoint(x: w / 2.0, y: 0))
                    path.addLine(to: CGPoint(x: w - tr, y: 0))
                    path.addArc(center: CGPoint(x: w - tr, y: tr), radius: tr, startAngle: Angle(degrees: -90), endAngle: Angle(degrees: 0), clockwise: false)
                    path.addLine(to: CGPoint(x: w, y: h - br))
                    path.addArc(center: CGPoint(x: w - br, y: h - br), radius: br, startAngle: Angle(degrees: 0), endAngle: Angle(degrees: 90), clockwise: false)
                    path.addLine(to: CGPoint(x: bl, y: h))
                    path.addArc(center: CGPoint(x: bl, y: h - bl), radius: bl, startAngle: Angle(degrees: 90), endAngle: Angle(degrees: 180), clockwise: false)
                    path.addLine(to: CGPoint(x: 0, y: tl))
                    path.addArc(center: CGPoint(x: tl, y: tl), radius: tl, startAngle: Angle(degrees: 180), endAngle: Angle(degrees: 270), clockwise: false)
                }
                .fill(self.color)
            }
        }
    }
}
