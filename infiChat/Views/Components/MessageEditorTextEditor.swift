//
//  MessageEditorTextEditor.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorTextEditor: View {
    @EnvironmentObject var appState: AppState
    var body: some View {
        ZStack(alignment: .trailing) {
            TextEditor(text: $appState.typingMessage)
                .textFieldStyle(.plain)
                .scrollIndicators(.never)
                .scrollContentBackground(.hidden)
                .autocorrectionDisabled()
            #if os(macOS)
                .font(.system(size: 14))
                .padding(15)
            #else
                .padding(EdgeInsets(top: 3, leading: 15, bottom: 3, trailing: 15))
                .overlay {
                    if appState.typingMessage.isEmpty {
                        HStack {
                            Text("Message").foregroundColor(.textSubdued)
                            Spacer()
                        }
                        .padding(.leading, 20)
                        .frame(minHeight: 44)
                        .font(.system(size: 14))
                    }
                }
            #endif
                .frame(minHeight: 44, maxHeight: 400)
                .fixedSize(horizontal: false, vertical: true)
                .background(RoundedRectangle(cornerRadius: 22).stroke(.borderBase, lineWidth: 0.5))
                .onChange(of: appState.typingMessage) { newValue in
                    searchPrompts(newValue)
                }
            #if os(macOS)
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didUpdateNotification)) { _ in
                    guard
                        let event = NSApp.currentEvent,
                        event.type == .keyDown,
                        event.keyCode == 36
                    else {
                        return
                    }
                    if !appState.typingMessage.isEmpty, !appState.typingMessage.hasPrefix("/") {
                        appState.startGenerateing(appState.selectedPrompt)
                    }
                }
            #endif

            if appState.isResponding {
                LoadingSpinner()
            }
        }
    }

    private func searchPrompts(_ query: String) {
        withAnimation {
            if !query.hasPrefix("/") {
                appState.filteredPrompts = []
            } else {
                let trimmedValue = query.trimmingCharacters(in: CharacterSet(charactersIn: "/"))

                if trimmedValue.isEmpty {
                    appState.filteredPrompts = Array(appState.prompts)
                    print("trimmedValue", appState.filteredPrompts)
                } else {
                    appState.filteredPrompts = appState.prompts.lazy.filter { prompt in
                        (prompt.name ?? "").localizedCaseInsensitiveContains(trimmedValue) || (prompt.name?.romanized ?? "").localizedCaseInsensitiveContains(trimmedValue)
                    }.map { $0 }
                }
            }
        }
    }
}

#Preview {
    MessageEditorTextEditor()
}
