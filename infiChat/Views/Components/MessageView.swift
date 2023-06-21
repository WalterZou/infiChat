//
//  MessageView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import MarkdownUI
import SwiftUI

struct MessageView: View {
    @ObservedObject var message: Message
    var body: some View {
        VStack { // 控制消息的左右对齐
            Markdown {
                message.content!
            }
            .markdownTextStyle {
                ForegroundColor(getForegroundColor())
            }
            .padding(10)
            .background(getBackgroundColor())
            .cornerRadius(10)
        }
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity, alignment: getMessageAlignment())
    }

    private func getForegroundColor() -> Color {
        return Color(message.role == "assistant" ? "MsgTextColor" : "PrimaryBGTextColor")
    }

    private func getBackgroundColor() -> Color {
        return Color(message.role == "assistant" ? "MsgBGColor" : "PrimaryColor")
    }

    private func getMessageAlignment() -> Alignment {
        return message.role == "assistant" ? .leading : .trailing
    }
}
