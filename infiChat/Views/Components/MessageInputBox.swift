//
//  MessageInputBox.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct MessageInputBox: View {
    @EnvironmentObject var appState: AppState
    @FocusState var isFocused

    var body: some View {
        VStack(spacing: 0) {
            PasteBoardTextCard()
            TextEditor(text: $appState.typingMessage)
                .textFieldStyle(.plain)
                .scrollIndicators(.never)
                .scrollContentBackground(.hidden)
                .autocorrectionDisabled()
                .tint(.action)
                .focused($isFocused)
                .padding(.horizontal, 15)
                .padding(.vertical, 2)
            #if os(macOS)
                .padding(.vertical, 9)
                .font(.system(size: 14))
                .onAppear {
                    // TODO: 修复当输入法候选词窗口时Enter确认候选词导致的误提交
                    NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                        let isReturnKey = nsevent.keyCode == 36
                        let isBackspaceKey = nsevent.keyCode == 51
                        let hasOnlyReturnKey = nsevent.modifierFlags.intersection([.shift]).isEmpty && isReturnKey
                        let isMessageNotEmpty = !(appState.typingMessage.isEmpty && appState.pasteboardText.isEmpty)
                        let isFilteredCommandsEmpty = appState.filteredCommands.isEmpty
                      
                        if hasOnlyReturnKey, isFilteredCommandsEmpty {
                            if isMessageNotEmpty {
                                appState.startGenerating()
                            }
                            return nil
                        }

                        if isBackspaceKey, appState.typingMessage.isEmpty {
                            appState.pasteboardText = ""
                            return nil
                        }

                        return nsevent
                    }
                }
            #endif
                .frame(minHeight: 40, maxHeight: 400)
                .fixedSize(horizontal: false, vertical: true)

                .overlay {
                    if appState.typingMessage.isEmpty {
                        HStack {
                            Text("/ or Message").foregroundColor(.textSubdued)
                            Spacer()
                        }
                        .padding(.leading, 20)
                        .frame(minHeight: 40)
                        #if os(macOS)
                            .font(.system(size: 14))
                        #endif
                    }
                }
                .onChange(of: appState.typingMessage) { newValue in
                    searchCommands(newValue)
                }
        }
        .background(RoundedRectangle(cornerRadius: 20).stroke(isFocused ? .textBase : .borderBase, lineWidth: 0.5))
        .onAppear {
            #if os(iOS)
                NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                    withAnimation {
                        appState.showCommandPanel = false
                    }
                }
                NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { _ in
                    withAnimation {
                        appState.showCommandPanel = true
                        searchCommands(appState.typingMessage)
                    }
                }
            #endif
        }
    }

    private func searchCommands(_ query: String) {
        withAnimation {
            if !query.hasPrefix("/") {
                appState.showCommandPanel = false
                appState.filteredCommands.removeAll()
            } else {
                let trimmedValue = query.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                withAnimation {
                    appState.showCommandPanel = true
                    if trimmedValue.isEmpty {
                        appState.filteredCommands = Array(appState.commands)
                    } else {
                        appState.filteredCommands = appState.commands.lazy.filter { command in
                            (command.name ?? "").localizedCaseInsensitiveContains(trimmedValue) || (command.name?.romanized ?? "").localizedCaseInsensitiveContains(trimmedValue)
                        }.map { $0 }
                    }
                }
                appState.inlineCommand = appState.commands.first { query.contains("/\($0.name ?? "") ") }
            }
        }
    }
}

#Preview {
    MessageInputBox()
}
