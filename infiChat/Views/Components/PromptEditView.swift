//
//  PromptEditView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//
#if os(iOS)
    import MCEmojiPicker
#endif
import SwiftUI

struct PromptEditView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedPrompt: Prompt?
    @State private var promptName = ""
    @State private var promptContent = ""
    @State private var selectedEmoji = "✨"
    @State private var sheetTitle = "Create New Prompt"
    @State private var showEmojiPicker = false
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
            let newPrompt = appState.store.newPrompt(name: promptName, content: promptContent, icon: selectedEmoji)
            appState.prompts.insert(newPrompt, at: 0)
        }
        dismiss()
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                #if os(macOS)
                    VStack(alignment: .center) {
                        Text(sheetTitle)
                            .padding(.bottom, 20)
                            .font(.system(size: 16))
                    }
                #endif
                Text("Name").font(.system(size: 24)).fontWeight(/*@START_MENU_TOKEN@*/ .bold/*@END_MENU_TOKEN@*/).foregroundStyle(.textSubdued)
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
                    #else
                        TextField("Icon", text: $selectedEmoji)
                            .frame(width: 50, height: 50)
                            .font(.system(size: 30))
                            .background(.ultraThinMaterial)
                            .cornerRadius(5)
                    #endif
                    TextField("Name", text: $promptName)

                        .padding(.horizontal, 15)
                        .frame(height: 50)
                        .background(.ultraThinMaterial)

                        .cornerRadius(5)
                }
                Text("Prompt").font(.system(size: 24)).fontWeight(/*@START_MENU_TOKEN@*/ .bold/*@END_MENU_TOKEN@*/).foregroundStyle(.textSubdued).padding(.top, 30)
                TextEditor(text: $promptContent)
                    .scrollIndicators(.hidden)
                    .scrollContentBackground(.hidden)
                    .autocorrectionDisabled()
                    .frame(minWidth: 300, minHeight: 400, maxHeight: 600)
                    .padding(15)
                    .background(.ultraThinMaterial)
                    .cornerRadius(10)
                Spacer()
            }
            .padding(20)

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
