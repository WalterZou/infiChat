//
//  CommandEditView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//
#if os(iOS)
import MCEmojiPicker
#endif
import SwiftUI

struct CommandEditView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedCommand: Command?
    @State private var commandName = ""
    @State private var commandContent = ""
    @State private var selectedEmoji = "✨"
    @State private var sheetTitle = "Create New Command"
    @State private var showEmojiPicker = false
    @FocusState var emojiTextFieldIsFocused: Bool
    @Environment(\.dismiss) var dismiss

    private func getSeletedCommandIndex() -> Int? {
        return appState.commands.firstIndex(where: { $0.id == self.selectedCommand?.id })
    }

    private func saveCommand() {
        if let seletedCommandIndex = getSeletedCommandIndex() {
            selectedCommand?.name = commandName
            selectedCommand?.content = commandContent
            appState.commands[seletedCommandIndex] = selectedCommand!
            appState.store.contextSave()
        } else {
            let newCommand = appState.store.newCommand(name: commandName, content: commandContent, icon: selectedEmoji)
            appState.commands.insert(newCommand, at: 0)
        }
        dismiss()
    }

    var body: some View {
        NavigationStack {
            Form {
#if os(macOS)
                VStack(alignment: .center) {
                    Text(sheetTitle)
                        .padding(.vertical, 15)
                        .font(.system(size: 16))
                }

#endif
                Section("Icon & Name") {
                    HStack {
#if os(iOS)
                        Button(selectedEmoji) {
                            showEmojiPicker.toggle()
                        }
                        .frame(width: 50, height: 50)
                        .font(.system(size: 24))
                        .background(.ultraThinMaterial)
                        .cornerRadius(5)
                        .emojiPicker(
                            isPresented: $showEmojiPicker,
                            selectedEmoji: $selectedEmoji
                        )
#endif
#if os(macOS)

                        ZStack {
                            TextField("", text: $selectedEmoji)
                                .frame(width: 30, height: 30)
                                .font(.system(size: 16))
                                .textFieldStyle(.plain)
                                .opacity(0)
                                .focused($emojiTextFieldIsFocused)
                                .onChange(of: selectedEmoji) { value in
                                    var emoji = ""
                                    for scalar in value.unicodeScalars.reversed() {
                                        if scalar.properties.isEmoji {
                                            emoji = String(scalar)
                                            break
                                        }
                                    }
                                    selectedEmoji = emoji
                                }
                            Button {
                                emojiTextFieldIsFocused = true
                                NSApplication.shared.orderFrontCharacterPalette(nil)
                            } label: {
                                Text(selectedEmoji).font(.system(size: 20))
                            }
                            .buttonStyle(.plain)
                            .frame(width: 30, height: 30)
                            .background(.backgroundPrimary)
                            .cornerRadius(5)
                            .keyboardShortcut(.space, modifiers: [.control, .command])
                        }

#endif

                        TextField("", text: $commandName, prompt: Text("Name"))
                            .padding(.horizontal, 15)
#if os(iOS)
                            .frame(height: 50)
#else
                            .frame(height: 30)
                            .textFieldStyle(.plain)
                            .background(.backgroundPrimary)
#endif
                            .cornerRadius(5)
                    }
                }

                Section("Command") {
                    TextEditor(text: $commandContent)
                        .scrollIndicators(.hidden)
                        .scrollContentBackground(.hidden)
                        .autocorrectionDisabled()
                        .frame(minHeight: 400, maxHeight: 600)
                        .padding(15)
#if os(macOS)
                        .textFieldStyle(.plain)
                        .background(.backgroundPrimary)
                        .scrollIndicators(.never)
                        .frame(minWidth: 200, minHeight: 200, maxHeight: 600)
#endif
                        .cornerRadius(10)
                }
            }
#if os(macOS)
            .padding(.horizontal, 20)
#endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: { dismiss() }) {
                        Text("Cancel")
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text(sheetTitle)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: saveCommand) {
                        Text("Save")
                    }
                }
            }
            .onAppear {
                if let selectedCommand = selectedCommand {
                    commandName = selectedCommand.name ?? ""
                    commandContent = selectedCommand.content ?? ""
                    sheetTitle = "Edit Command"
                }
            }
        }
    }
}
