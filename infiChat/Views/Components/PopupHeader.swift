//
//  PopupHeader.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct PopupHeader<Content: View>: View {
    @EnvironmentObject var appState: AppState
    @State var title: String?
    @State var showDragBar: Bool = true
    @State var showCloseButton: Bool = false
    var extra: () -> Content?

    var body: some View {
        VStack(alignment: .center) {
            HStack {
                if let title = title, !title.isEmpty {
                    Text(title).font(.system(size: 16))
                }
                Spacer()
                extra() // 使用尾随闭包来调用 extra
                if showCloseButton {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.textSubdued).font(.system(size: 14)).onTapGesture {
                        appState.dismissUniSheet()
                    }
                }
            }
            .padding(15)
            .overlay(alignment: .top) {
                if showDragBar {
                    Rectangle().frame(width: 20, height: 4).foregroundColor(.secondary).cornerRadius(2).padding(.top, 10)
                }
            }
        }
        .background(.backgroundSecondary)
        .cornerRadius(tl: 20, tr: 20)
        .overlay(Rectangle().frame(height: 1, alignment: .top).foregroundColor(.borderNeutral), alignment: .bottom)
    }
}
