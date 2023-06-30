//
//  MessageEditorView.swift
//  infiChat
//
//  Created by Walter on 2023/6/19.
//
import CoreData
import OpenAI
import SwiftUI

struct MessageEditorView: View {
    @State private var selectedPrompt: [Prompt] = []
    @State private var filteredPrompts: [Prompt] = []
    @StateObject var chatData: ChatDataController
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
 
        let color: String = {
            switch colorType {
            case "FG":
                return isSelected ? "PrimaryBGTextColor" : "SecondaryFGColor"
            case "BD":
                return isSelected ? "PrimaryColor" : "SecondaryFGColor"
            default:
                return isSelected ? "PrimaryColor" : "PageBGColor"
            }
        }()
    
        return Color(color)
    }
    
    private func sendMessage() {
        Task {
            await chatData.fetchChatResult(chatData.typingMessage, prompt: selectedPrompt.first)
        }
    }
    
    private func isDisabled() -> Bool {
        return !chatData.isResponding && chatData.typingMessage.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            // 快捷 SystemPrompt
            HStack {
                Button(action: {}, label: {
                    Image(systemName: "sparkles")
                        .foregroundColor(Color("SecondaryFGColor"))
                }).buttonStyle(.plain)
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
                                    .stroke(getPromptColors(prompt, "BD")!, lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .onTapGesture {
                                if isSelected(prompt) {
                                    selectedPrompt.removeAll()
                                } else {
                                    selectedPrompt = [prompt]
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            
            HStack {
                Button(action: { chatData.createNewChat() }, label: {
                    Image(systemName: "eraser")
                }).buttonStyle(.plain)
                // 输入框：TextEditor 拓展支持 placeholder
              
                ZStack(alignment: .leading) {
                    TextEditor(text: $chatData.typingMessage)
                        .scrollIndicators(.hidden)
                        .scrollContentBackground(.hidden)
                        .autocorrectionDisabled()
                        .accentColor(Color("PrimaryColor"))
                        .font(.system(size: 14))
                        .frame(maxHeight: 200)
                        .fixedSize(horizontal: false, vertical: true)
                        .focused($focusedField, equals: .textEditor)
                        .onAppear {
                            focusedField = .textEditor
                        }
                        .onChange(of: chatData.typingMessage) { newValue in
                            focusedField = .textEditor
                            if newValue.hasPrefix("/") {
                                let trimmedValue = newValue.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                                if !trimmedValue.isEmpty {
                                    filteredPrompts = chatData.prompts.filter { ($0.name ?? "").localizedCaseInsensitiveContains(trimmedValue) }
                                } else {
                                    filteredPrompts = Array(chatData.prompts)
                                }
                            }
                        }
              
                    if chatData.typingMessage.isEmpty {
                        TextField("/查找命令，Enter提交，Shift+Enter换行", text: $chatData.typingMessage)
                            .accentColor(Color("PrimaryColor"))
                            .focused($focusedField, equals: .placeholder)
                            .onAppear {
                                focusedField = .placeholder
                            }
                            .textFieldStyle(.plain)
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
