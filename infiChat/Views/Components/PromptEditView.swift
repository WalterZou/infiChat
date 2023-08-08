//
//  PromptEditView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//

import SwiftUI

struct PromptEditView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedPrompt: Prompt?
    @State private var promptName = ""
    @State private var promptContent = ""
    @State private var sheetTitle = "Create New Prompt"
    @Environment(\.dismiss) var dismiss

    private func getSeletedPromptIndex() -> Int? {
        return appState.prompts.firstIndex(where: { $0.id == self.selectedPrompt?.id })
    }

    private func savePrompt() {
        if let seletedPromptIndex = getSeletedPromptIndex() {
            selectedPrompt?.name = promptName
            selectedPrompt?.content = promptContent
            appState.prompts[seletedPromptIndex] = selectedPrompt!
            appState.store.contextSave()
        } else {
            let newPrompt = appState.store.newPrompt(name: promptName, content: promptContent)
            appState.prompts.insert(newPrompt, at: 0)
        }
        dismiss()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(iOS)
                    Form {
                        Section(header: Text("Name:")) {
                            TextField("PromptName", text: $promptName)
                        }
                        Section(header: Text("Prompt:")) {
                            TextEditor(text: $promptContent)
                                .frame(minHeight: 500)
                        }
                    }
                #elseif os(macOS)
                    VStack(alignment: .leading) {
                        VStack(alignment: .center) {
                            Text(sheetTitle)
                                .padding(.bottom, 20)
                                .font(.system(size: 16))
                        }
                        Text("Name")
                        VStack(spacing: 0) {
                            TextField("", text: $promptName)
                                .textFieldStyle(.plain)
                                .frame(minWidth: 300)
                        }
                        .padding(15)
                        .cornerRadius(10)
                        Text("Prompt")
                        VStack {
                            TextEditor(text: $promptContent)
                                .scrollIndicators(.hidden)
                                .scrollContentBackground(.hidden)
                                .autocorrectionDisabled()
                                .frame(minWidth: 300, minHeight: 200, maxHeight: 400)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(0)
                        }
                        .padding(15)
                        .cornerRadius(10)
                    }
                    .padding(30)
                #endif
            }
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
                    Button(action: savePrompt) {
                        Text("Save")
                    }
                }
            }
            .onAppear {
                if let selectedPrompt = selectedPrompt {
                    promptName = selectedPrompt.name ?? ""
                    promptContent = selectedPrompt.content ?? ""
                    sheetTitle = "Edit Prompt"
                }
            }
        }
    }
}
