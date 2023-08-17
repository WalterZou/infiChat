//
//  Settings.swift
//  infiChat
//
//  Created by Walter on 2023/7/17.
//

import OpenAI
import SwiftUI
#if os(macOS)
import KeyboardShortcuts
#endif

struct Settings: View {
    var body: some View {
#if os(macOS)
        VStack {
            PopupHeader(title: "Settings", extra: { EmptyView() })
            Form {
                ChatSettings()
                KeyboardShortcuts.Recorder("HotKey", name: .activeApp)
            }
            .padding(20)
            Spacer()
        }
        .background(.ultraThinMaterial)
        .cornerRadius(tl: 15, tr: 15)

#else
        NavigationStack {
            Form {
                ChatSettings()
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings").fontWeight(.bold)
                }
            }
        }

#endif
    }
}

#Preview {
    Settings()
}
