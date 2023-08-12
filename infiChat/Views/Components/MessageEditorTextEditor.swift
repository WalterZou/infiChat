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
                .padding(10)
                .frame(minHeight: 64, maxHeight: 400)
                .background(RoundedRectangle(cornerRadius: 10).stroke(.borderBase, lineWidth: 0.5))
                .onAppear {
                    #if os(macOS)
//                    TODO: 修复中文输入法Enter确认候选词导致的误提交
                        NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                            let isReturnKey = nsevent.keyCode == 36
                            let hasOnlyReturnKey = nsevent.modifierFlags.intersection([.shift]).isEmpty && isReturnKey
                            let isTypingMessageNotEmpty = !appState.typingMessage.trimmingCharacters(in: CharacterSet(charactersIn: "/")).isEmpty
                            let isFilteredPromptsEmpty = appState.filteredPrompts.isEmpty

                            if hasOnlyReturnKey, isTypingMessageNotEmpty, isFilteredPromptsEmpty {
                                appState.startGenerating(self.appState.selectedPrompt)
                                return nil
                            }
                            return nsevent
                        }

                    #endif
                }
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
