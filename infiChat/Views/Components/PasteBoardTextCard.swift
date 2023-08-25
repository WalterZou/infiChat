//
//  PasteBoardTextCard.swift
//  infiChat
//
//  Created by Walter on 2023/8/25.
//

import SwiftUI

struct PasteBoardTextCard: View {
    @EnvironmentObject var appState: AppState
    @State private var prevText: String = ""
    private var isShow: Bool {
        withAnimation(.easeInOut(duration: 0.2)) {
            !appState.pasteboardText.isEmpty && appState.pasteboardText != prevText
        }
    }

    var body: some View {
        VStack {
            if isShow {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("From Pasteboard")
                        Spacer()
                        Image(systemName: "xmark.circle")
                            .onTapGesture {
                                prevText = appState.pasteboardText
                                appState.pasteboardText = ""
                            }
                    }
                    .foregroundColor(.textSubdued)
                    .font(.system(size: 10))
                    .padding(.bottom, 5)
                    Text(appState.pasteboardText)
                }
                .padding(5)
                .background(.ultraThinMaterial)
                .cornerRadius(10)
                .padding(EdgeInsets(top: 10, leading: 10, bottom: 0, trailing: 10))
                .transition(.move(edge: .top))
            }
        }
        .onChange(of: appState.pasteboardText) { _ in
            if !isShow {
                appState.pasteboardText = ""
            }
        }
    }
}
