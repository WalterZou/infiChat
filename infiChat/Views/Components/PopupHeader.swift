//
//  PopupHeader.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct PopupHeader<Content: View>: View {
    @State var title: String?
    @State var showDragBar: Bool? = true
    @State var showCloseButton: Bool? = false
    var extra: () -> Content? = { EmptyView() as? Content }

    var body: some View {
        VStack(alignment: .center) {
            HStack {
                if let title = title, !title.isEmpty {
                    Text(title).font(.system(size: 16))
                }
                Spacer()
                extra() // 使用尾随闭包来调用 extra
                if let showCloseButton = showCloseButton, extra() == nil && showCloseButton {
                    Image(systemName: "xmark.circle").foregroundColor(.secondary)
                }
            }
            .padding(15)
            .cornerRadius(tl: 20, tr: 20)
            .overlay(alignment: .top) {
                if let showDragBar = showDragBar, showDragBar {
                    Rectangle().frame(width: 20, height: 4).foregroundColor(.secondary).cornerRadius(2).padding(.top, 10)
                }
            }
        }
        .cornerRadius(tl: 20, tr: 20)
        .overlay(Rectangle().frame(width: nil, height: 0.5, alignment: .top).foregroundColor(.borderSubdued), alignment: .bottom)
    }
}
