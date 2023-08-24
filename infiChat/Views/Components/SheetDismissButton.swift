//
//  SheetDismissButton.swift
//  infiChat
//
//  Created by Walter on 2023/8/23.
//

import SwiftUI

struct SheetDismissButton: View {
    @EnvironmentObject var appState: AppState
    @State var text: String? = nil
    var body: some View {
        Button(action: {
            appState.dismissUniSheet()
        }, label: {
            if let text = text {
                Text(text)
            } else {
                Image(systemName: "xmark.circle.fill").foregroundStyle(.ultraThinMaterial).font(.system(size: 14))
            }
        })
    }
}

#Preview {
    SheetDismissButton()
}
