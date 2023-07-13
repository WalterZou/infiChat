//
//  MessageEditorView.swift
//  infiChat
//
//  Created by Walter on 2023/6/19.
//
import CoreData
import OpenAI
import SwiftUI
#if os(macOS)
    import AppKit
#endif

struct MessageEditorView: View {
    @State private var selectedPrompt: [Prompt] = []
    @State private var filteredPrompts: [Prompt] = []
    @StateObject var chatData: ChatData
    @FocusState private var focusedField: Field?

    enum Field {
        case textEditor
        case placeholder
    }

    private func isSelected(_ prompt: Prompt) -> Bool {
        return !selectedPrompt.isEmpty && selectedPrompt.first?.id == prompt.id
    }

    private func getPromptColors(_ prompt: Prompt, _ colorType: String?) -> Color? {
        let isSelected = isSelected(prompt)
        let promptMode = chatData.promptMode

        let color: String = {
            switch colorType {
            case "FG":
                return !isSelected ? "SecondaryFGColor" : promptMode == .userInputWithSystemMessageAndContext ? "PrimaryBGTextColor" : "PrimaryColor"
            case "BD":
                return !isSelected ? "SecondaryFGColor" : "PrimaryColor"
            default:
                return isSelected && promptMode == .userInputWithSystemMessageAndContext ? "PrimaryColor" : "PageBGColor"
            }
        }()

        return Color(color)
    }

    private func togglePromptMode(_ prompt: Prompt) {
        if chatData.typingMessage.hasPrefix("/") { chatData.typingMessage = ""
        }
        switch chatData.promptMode {
        case .userInputOnly:
            chatData.promptMode = .userInputWithSystemMessage
            selectedPrompt = [prompt]
        case .userInputWithSystemMessage:
            chatData.promptMode = isSelected(prompt) ? .userInputWithSystemMessageAndContext : .userInputOnly
            selectedPrompt = [prompt]
        case .userInputWithSystemMessageAndContext:
            chatData.promptMode = isSelected(prompt) ? .userInputOnly : .userInputWithSystemMessage
            selectedPrompt = isSelected(prompt) ? [] : [prompt]
        }
    }

    private func sendMessage() {
        Task {
            await chatData.fetchChatResult(chatData.typingMessage, selectedPrompt.first)
        }
    }

    private func isDisabled() -> Bool {
        return !chatData.isResponding && chatData.typingMessage.isEmpty
    }

    private func filterPrompt(_ newValue: String) {
        if newValue.hasPrefix("/") {
            let trimmedValue = newValue.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if !trimmedValue.isEmpty {
                filteredPrompts = chatData.prompts.filter { prompt in
                    if let name = prompt.name {
                        return name.localizedCaseInsensitiveContains(trimmedValue) || name.localizedStandardContains(trimmedValue) || romanized(name).localizedCaseInsensitiveContains(trimmedValue)
                    } else {
                        return false
                    }
                }
            } else {
                filteredPrompts = Array(chatData.prompts)
            }
        }
    }

    private func romanized(_ string: String) -> String {
        let stringReference = NSMutableString(string: string) as CFMutableString
        CFStringTransform(stringReference, nil, kCFStringTransformToLatin, false)
        CFStringTransform(stringReference, nil, kCFStringTransformStripCombiningMarks, false)
        return stringReference as String
    }

    var body: some View {
        VStack(spacing: 0) {
            // 快捷 SystemPrompt
            HStack {
                NavigationLink {
                    PromptsView(chatData: chatData)
                } label: {
                    Image(systemName: "sparkles")
                        .foregroundColor(Color("SecondaryFGColor"))
                }.buttonStyle(.plain)
                ScrollView([.horizontal]) {
                    HStack(spacing: 10) {
                        ForEach(filteredPrompts) { prompt in
                            VStack {
                                Text(prompt.name ?? "").font(.system(size: 12))
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 24, alignment: .leading)
                            .foregroundColor(getPromptColors(prompt, "FG"))
                            .background(getPromptColors(prompt, "BG"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(getPromptColors(prompt, "BD")!, lineWidth: isSelected(prompt) ? 3 : 1)
                            )
                            .cornerRadius(12)
                            .onTapGesture {
                                togglePromptMode(prompt)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 10)

            HStack {
                ZStack(alignment: .leading) {
                    TextEditor(text: $chatData.typingMessage)
                        .scrollIndicators(.hidden)
                        .scrollContentBackground(.hidden)
                        .autocorrectionDisabled()
                        .accentColor(Color("PrimaryColor"))
                        .frame(maxHeight: 200)
                        .fixedSize(horizontal: false, vertical: true)
                        .focused($focusedField, equals: .textEditor)
                        .onAppear {
                            focusedField = .textEditor
                            #if os(macOS)
                                NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                                    if nsevent.keyCode == 36, !nsevent.modifierFlags.contains(.option) {
                                        if !nsevent.modifierFlags.contains(.shift) {
                                            sendMessage()
                                        }
                                    }
                                    return nsevent
                                }
                            #endif
                        }
                        .onChange(of: chatData.typingMessage) { newValue in
                            focusedField = .textEditor
                            filterPrompt(newValue)
                        }

                    if chatData.typingMessage.isEmpty {
                        TextField("/查找命令，Enter提交，Shift+Enter换行", text: $chatData.typingMessage)
                            .accentColor(Color("PrimaryColor"))
                            .focused($focusedField, equals: .placeholder)
                            .onAppear {
                                focusedField = .placeholder
                            }
                            .textFieldStyle(.plain)
                            .padding(.leading, 5)
                    }
                }
                #if os(macOS)
                .padding(.vertical, 10)
                #endif
                .padding(.horizontal, 15)
                .frame(minHeight: 40)
                .background(Color("TextEditorBGColor"))
                .cornerRadius(20)
                .font(.system(size: 14))

                // 提交按钮
                VStack {
                    Button(action: {
                        if chatData.isResponding {
                            chatData.isResponding = false
                        } else {
                            sendMessage()
                        }
                    }, label: {
                        Image(systemName: chatData.isResponding ? "stop.circle.fill" : "arrow.up.circle.fill")
                            .resizable()
                            .frame(width: 30, height: 30)
                            .foregroundColor(Color("PrimaryColor"))
                    })
                    .buttonStyle(.plain)
                    .disabled(isDisabled())
                }
            }
            .padding(.horizontal, 15)
        }

        #if os(macOS)
        .padding(.bottom, 20)
        #endif
        .onAppear {
            filteredPrompts = chatData.prompts
        }
    }
}
