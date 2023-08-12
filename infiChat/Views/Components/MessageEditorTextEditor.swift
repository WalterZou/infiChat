//
//  MessageEditorTextEditor.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageEditorTextEditor: View {
    @EnvironmentObject var appState: AppState
    @FocusState var isFocused: Bool
    var body: some View {
        ZStack(alignment: .trailing) {
            TextEditor(text: $appState.typingMessage)
                .textFieldStyle(.plain)
                .scrollIndicators(.never)
                .scrollContentBackground(.hidden)
                .autocorrectionDisabled()
                .focused($isFocused)
            #if os(macOS)
                .font(.system(size: 14))
                .padding(15)
                .frame(minHeight: 64, maxHeight: 400)
                .background(RoundedRectangle(cornerRadius: 10).stroke(.borderBase, lineWidth: 0.5))
//                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didUpdateNotification)) { _ in
//                    guard
//                        let event = NSApp.currentEvent,
//                        event.type == .keyDown,
//                        event.keyCode == 36,
//                        event.modifierFlags.isEmpty
//                    else {
//                        return
//                    }
//
//                    if !appState.typingMessage.trimmingCharacters(in: CharacterSet(charactersIn: "/")).isEmpty, appState.filteredPrompts.isEmpty {
//                        appState.startGenerating(appState.selectedPrompt)
//                    }
//                }
            #else
                    .padding(.horizontal, 15)
                    .overlay {
                        if appState.typingMessage.isEmpty {
                            HStack {
                                Text("/ or Message").foregroundColor(.textSubdued)
                                Spacer()
                            }
                            .padding(.leading, 20)
                            .frame(minHeight: 40)
                            .font(.system(size: 14))
                        }
                    }
                    .frame(minHeight: 40, maxHeight: 400)
                    .background(RoundedRectangle(cornerRadius: 20).stroke(.borderBase, lineWidth: 0.5))
            #endif
                    .fixedSize(horizontal: false, vertical: true)
                    .onChange(of: appState.typingMessage) { newValue in
                        searchPrompts(newValue)
                    }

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
