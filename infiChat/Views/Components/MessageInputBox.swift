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
        ZStack(alignment: .trailing) {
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
                .padding(.top, 9)
                .font(.system(size: 14))
                .onAppear {
                    // TODO: 修复中文输入法Enter确认候选词导致的误提交
                    NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                        let isReturnKey = nsevent.keyCode == 36
                        let hasOnlyReturnKey = nsevent.modifierFlags.intersection([.shift]).isEmpty && isReturnKey
                        let isTypingMessageNotEmpty = !appState.typingMessage.trimmingCharacters(in: CharacterSet(charactersIn: "/")).isEmpty
                        let isFilteredCommandsEmpty = appState.filteredCommands.isEmpty

                        if hasOnlyReturnKey, isTypingMessageNotEmpty, isFilteredCommandsEmpty {
                            appState.startGenerating()
                            return nil
                        }
                        return nsevent
                    }
                }
            #endif
                .frame(minHeight: 40, maxHeight: 400)
                .fixedSize(horizontal: false, vertical: true)
                .background(RoundedRectangle(cornerRadius: 20).stroke(isFocused ? .textBase : .borderBase, lineWidth: 0.5))
                .overlay {
                    if appState.typingMessage.isEmpty {
                        HStack {
                            Text("@ or Message").foregroundColor(.textSubdued)
                            Spacer()
                        }
                        .padding(.leading, 20)
                        .frame(minHeight: 40)
                        .font(.system(size: 14))
                    }
                }
                .onChange(of: appState.typingMessage) { newValue in
                    searchCommands(newValue)
                }

            if appState.isResponding {
                LoadingSpinner()
            }
        }
        .onAppear {
            #if os(iOS)
                NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                    withAnimation {
                        appState.showCommandPanel = false
                    }
                }
                NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { _ in
                    withAnimation {
                        withAnimation {
                            appState.showCommandPanel = true
                        }
                    }
                }
            #endif
        }
    }

    private func searchCommands(_ query: String) {
        withAnimation {
            if !query.hasPrefix("@") {
                appState.showCommandPanel = false

            } else {
                let trimmedValue = query.trimmingCharacters(in: CharacterSet(charactersIn: "@"))
                withAnimation {
                    appState.showCommandPanel = true
                    if trimmedValue.isEmpty {
                        appState.filteredCommands = Array(appState.commands)
                    } else {
                        appState.filteredCommands = appState.commands.lazy.filter { command in
                            (command.name ?? "").localizedCaseInsensitiveContains(trimmedValue) || (command.name?.romanized ?? "").localizedCaseInsensitiveContains(trimmedValue)
                        }.map { $0 }
                    }

                    if let lastSpaceIndex = trimmedValue.lastIndex(of: " ") {
                        let trimmedWithoutLastSpace = trimmedValue.prefix(upTo: lastSpaceIndex)
                        let matchingCommand = appState.commands.first { command in
                            command.name?.localizedCaseInsensitiveCompare(trimmedWithoutLastSpace) == .orderedSame
                        }
                        appState.selectedCommand = matchingCommand
                    } else {
                        appState.selectedCommand = nil
                    }
                }
            }
        }
    }
}

#Preview {
    MessageInputBox()
}
