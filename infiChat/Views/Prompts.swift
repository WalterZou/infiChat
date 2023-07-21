//
//  PromptsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//

import SwiftUI

struct Prompts: View {
    @EnvironmentObject var chatData: ChatData
    @State private var isShowingSheet = false
    @State private var selectedPrompt: Prompt? = nil
    @State private var promptName = ""
    @State private var promptContent = ""
    @State private var sheetTitle = "New Prompt"

    var body: some View {
        VStack(spacing: 0) {
            #if os(iOS)
                Button(action: { openSheet() }) {
                    Label("New Prompt", systemImage: "plus")
                }
                .frame(height: 40)
                .frame(maxWidth: .infinity)
                .background(Color("PageBGColor"))
                .cornerRadius(20)
                .padding(.top, 20)
                .padding(.horizontal, 20)

            #endif
            List {
                ForEach(chatData.prompts) { prompt in
                    VStack(alignment: .leading) {
                        HStack {
                            Text(prompt.name ?? "")
                            Spacer()
                            Image(systemName: "square.and.pencil")
                                .foregroundColor(Color("SecondaryFGColor"))
                        }
                        HStack {
                            Rectangle()
                                .frame(width: 4)
                                .foregroundColor(Color("MsgBGColor"))
                            Text(prompt.content!)
                                .lineLimit(2)
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color("SecondaryFGColor"))
                    }
                    .padding(.vertical, 10)
                    .onTapGesture {
                        openSheet(prompt)
                    }
                }
                .onDelete {
                    chatData.prompts.remove(atOffsets: $0)
                    savePromptsOrder()
                }
                .onMove {
                    chatData.prompts.move(fromOffsets: $0, toOffset: $1)
                    savePromptsOrder()
                }
            }
            .sheet(
                isPresented: $isShowingSheet
            ) {
                PromptEditView(
                    chatData: chatData,
                    selectedPrompt: $selectedPrompt
                )
            }

            .toolbar {
                #if os(iOS)
                    EditButton()
                #endif

                #if os(macOS)
                    ToolbarItem(placement: .primaryAction) {
                        Button(action: { openSheet() }) {
                            Label("New Prompt", systemImage: "plus")
                        }
                        .help("New Prompt")
                    }
                #endif
            }
        }

        .navigationTitle("Prompts")
        .background(Color("ContentBGColor"))
    }

    func openSheet(_ prompt: Prompt? = nil) {
        selectedPrompt = prompt
        sheetTitle = (selectedPrompt != nil) ? "Edit Prompt" : "New Prompt"
        isShowingSheet = true
    }

    func savePromptsOrder() {
        let promptsOrder = chatData.prompts.compactMap { $0.id }
        UserDefaults.standard.promptsOrder = promptsOrder
    }
}

struct PromptsView_Previews: PreviewProvider {
    static var previews: some View {
        Prompts().environmentObject(ChatData()).previewDevice("iPhone 14 Pro Max")
    }
}
