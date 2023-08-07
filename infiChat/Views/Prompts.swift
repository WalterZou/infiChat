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
    @State private var promptsTab = "myPrompts"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                    PopupHeader(
                        title: "Prompts", extra: {
                            Button(action: { openSheet() }) {
                                Label("New Prompt", systemImage: "plus")
                            }.buttonStyle(.plain)
                        }
                    )
                #endif

                Picker("", selection: $promptsTab) {
                    Text("My Prompts(\(appState.prompts.count))").tag("myPrompts")
                    Text("Prompt Library").tag("promptLibrary")
                }
                .pickerStyle(.segmented)

                if promptsTab == "myPrompts" {
                    if appState.prompts.count > 0 {
                        List {
                            ForEach(appState.prompts) { prompt in
                                PromptItem(prompt: prompt)
                                    .onTapGesture {
                                        openSheet(prompt)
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

                    } else {
                        Spacer()
                        VStack(alignment: .center) {
                            Image(systemName: "sparkles").font(.system(size: 64)).padding(.bottom, 10)
                            Text("Import from Prompt Library \n or \n Add your own prompts").multilineTextAlignment(.center)
                        }.foregroundColor(.textSubdued)
                        Spacer()
                    }
                } else {
                    PromptLibrary()
                }
            }
            .sheet(
                isPresented: $isShowingSheet
            ) {
                PromptEditView(selectedPrompt: $selectedPrompt)
            }
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: { openSheet() }) {
                        Label("New Prompt", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Text("Prompts")
                }
            }
            #endif
        }.background(.backgroundPrimary)
    }

    func openSheet(_ prompt: Prompt? = nil) {
        selectedPrompt = prompt
        sheetTitle = (selectedPrompt != nil) ? "Edit Prompt" : "New Prompt"
        isShowingSheet = true
        #if os(macOS)
            let window = NSWindowController(window: NSWindow())
            window.contentViewController = NSHostingController(rootView: PromptEditView(selectedPrompt: $selectedPrompt))
        #endif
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
