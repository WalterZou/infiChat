//
//  AgentEditView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//
#if os(iOS)
import MCEmojiPicker
#endif
import SwiftUI

struct AgentEditView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedAgent: Agent?
    @State private var agentName = ""
    @State private var agentContent = ""
    @State private var selectedEmoji = "✨"
    @State private var sheetTitle = "Create New Agent"
    @State private var showEmojiPicker = false
    @FocusState var emojiTextFieldIsFocused: Bool
    @Environment(\.dismiss) var dismiss

    private func getSeletedAgentIndex() -> Int? {
        return appState.agents.firstIndex(where: { $0.id == self.selectedAgent?.id })
    }

    private func saveAgent() {
        if let seletedAgentIndex = getSeletedAgentIndex() {
            selectedAgent?.name = agentName
            selectedAgent?.content = agentContent
            appState.agents[seletedAgentIndex] = selectedAgent!
            appState.store.contextSave()
        } else {
            let newAgent = appState.store.newAgent(name: agentName, content: agentContent, icon: selectedEmoji)
            appState.agents.insert(newAgent, at: 0)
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
                            .keyboardShortcut(.space, modifiers: [.control, .agent])
                        }

#endif

                        TextField("", text: $agentName, prompt: Text("Name"))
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

                Section("Agent") {
                    TextEditor(text: $agentContent)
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
                    Button(action: saveAgent) {
                        Text("Save")
                    }
                }
            }
            .onAppear {
                if let selectedAgent = selectedAgent {
                    agentName = selectedAgent.name ?? ""
                    agentContent = selectedAgent.content ?? ""
                    sheetTitle = "Edit Agent"
                }
            }
        }
    }
}
