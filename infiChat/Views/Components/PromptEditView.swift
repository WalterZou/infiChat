//
//  PromptEditView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//

import SwiftUI

struct PromptEditView: View {
    @StateObject var chatData: ChatData
    @Binding var selectedPrompt: Prompt?
    @State private var promptName = ""
    @State private var promptContent = ""
    @State private var sheetTitle = "Create New Prompt"
    @Environment(\.presentationMode) var presentationMode

    private func getSeletedPromptIndex() -> Int? {
        return chatData.prompts.firstIndex(where: { $0.id == self.selectedPrompt?.id })
    }

    private func closeSheet() {
        presentationMode.wrappedValue.dismiss()
    }

    private func savePrompt() {
        let viewContext = chatData.viewContext
        if let seletedPromptIndex = getSeletedPromptIndex() {
            selectedPrompt?.name = promptName
            selectedPrompt?.content = promptContent
            chatData.prompts[seletedPromptIndex] = selectedPrompt!
        } else {
            let newPrompt = Prompt(context: viewContext)
            newPrompt.id = UUID()
            newPrompt.name = promptName
            newPrompt.content = promptContent
            chatData.prompts.insert(newPrompt, at: 0)
        }
        if viewContext.hasChanges {
            try? viewContext.save()
        }
        closeSheet()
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
                            .frame(minHeight: 200)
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
                            .accentColor(Color("PrimaryColor"))
                            .textFieldStyle(.plain)
                            .frame(minWidth: 300)
                    }
                    .padding(15)
                    .background(Color("PageBGColor"))
                    .cornerRadius(10)
                    Text("Prompt")
                    VStack {
                        TextEditor(text: $promptContent)
                            .scrollIndicators(.hidden)
                            .scrollContentBackground(.hidden)
                            .autocorrectionDisabled()
                            .accentColor(Color("PrimaryColor"))
                            .frame(minWidth: 300, minHeight: 200, maxHeight: 400)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(0)
                    }
                    .padding(15)
                    .background(Color("PageBGColor"))
                    .cornerRadius(10)
                }
                .padding(30)
                #endif
            }

            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: closeSheet) {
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

// struct PromptEditView_Previews: PreviewProvider {
//    static var chatData = ChatData()
//    @State var isPresenting = false
//    static var previews: some View {
//        PromptEditView(chatData: chatData, selectedPrompt: nil).previewDevice("iPhone 14 Pro Max")
//        PromptEditView(chatData: chatData, selectedPrompt: nil).previewDevice("Macbook Pro 16")
//    }
// }
