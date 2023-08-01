//
//  PromptsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//

import SwiftUI

struct Prompts: View {
    @EnvironmentObject var appState: AppState
    @State private var isShowingSheet = false
    @State private var selectedPrompt: Prompt? = nil
    @State private var promptName = ""
    @State private var promptContent = ""
    @State private var sheetTitle = "New Prompt"

    var body: some View {
        VStack(spacing: 0) {
            Button(action: { openSheet() }) {
                Label("New Prompt", systemImage: "plus")
            }
            .buttonStyle(.plain)
            .frame(height: 40)
            .frame(maxWidth: .infinity)
            .background(Color("AccentColor"))
            .foregroundColor(Color("AccentBGTextColor"))
            .cornerRadius(20)
            #if os(iOS)
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
            #elseif os(macOS)
                .padding(.bottom, 15)
            #endif
                .onTapGesture {
                    openSheet()
                }
            List {
                ForEach(appState.prompts) { prompt in
                    HStack {
                        #if os(macOS)
                            Image(systemName: "line.3.horizontal").foregroundColor(Color("SecondaryFGColor").opacity(0.5))
                        #endif
                        VStack(alignment: .leading) {
                            HStack {
                                Text(prompt.name ?? "")
                                Spacer()
                            }
                            HStack {
                                Rectangle()
                                    .frame(width: 4)
                                    .foregroundColor(Color("SecondaryFGColor").opacity(0.2))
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
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color("SecondaryFGColor").opacity(0.5))
                    }
                }
                .onDelete {
                    appState.prompts.remove(atOffsets: $0)
                    savePromptsOrder()
                }
                .onMove {
                    appState.prompts.move(fromOffsets: $0, toOffset: $1)
                    savePromptsOrder()
                }
            }
            .background(Color("PageBGColor"))
            .sheet(
                isPresented: $isShowingSheet
            ) {
                PromptEditView(
                    appState: appState,
                    selectedPrompt: $selectedPrompt
                )
            }

            .toolbar {
                #if os(iOS)
                    EditButton()
                #endif
            }
        }
        .navigationTitle("Prompts")
        #if os(macOS)
            .frame(height: 400)
            .cornerRadius(tl: 15, tr: 15)
            .padding(30)
        #endif
    }

    func openSheet(_ prompt: Prompt? = nil) {
        selectedPrompt = prompt
        sheetTitle = (selectedPrompt != nil) ? "Edit Prompt" : "New Prompt"
        isShowingSheet = true
    }

    func savePromptsOrder() {
        let promptsOrder = appState.prompts.compactMap { $0.id }
        UserDefaults.standard.promptsOrder = promptsOrder
    }
}

struct PromptsView_Previews: PreviewProvider {
    static var previews: some View {
        Prompts().environmentObject(AppState())
    }
}
