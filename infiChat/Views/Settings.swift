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
    @EnvironmentObject var appState: AppState
    @AppStorage("textFromClipboard") var textFromClipboard: Bool = UserDefaults.standard.textFromClipboard

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                PopupHeader(title: "Settings", extra: { EmptyView() })
                #endif

                Form {
                    ChatSettings()
                    if UserDefaults.standard.apiToken.isEmpty {
                        Section {
                            Text("Please set up your OpenAI API Key. You can apply for it on the official OpenAI website.").foregroundStyle(.action)
                            Link(destination: URL(string: "https://platform.openai.com/account/api-keys")!) {
                                HStack {
                                    Text("https://platform.openai.com/account/api-keys")
                                    Spacer()
                                    Image(systemName: "chevron.right.circle")
                                }
                            }
                            .font(.footnote)
                        }
                    }
                    #if os(macOS)
                    Section("System") {
                        KeyboardShortcuts.Recorder("HotKey", name: .activeApp)

                        Toggle("Text from clipboard", isOn: $textFromClipboard)
                        Text("Retrieve text from the clipboard when awakening the app using keyboard shortcut.(The change will take effect after restarting the app.)").font(.footnote)
                    }
                    #endif
                }
                #if os(macOS)
                .padding(20)
                .padding(.bottom, 40)
                .background(.ultraThinMaterial)
                #endif
            }

            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings").fontWeight(.bold)
                }
                ToolbarItem(placement: .confirmationAction) {
                    SheetDismissButton(text: "Done")
                }
            }
            #endif
        }
    }
}

#Preview {
    Settings()
}
