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

struct MessageEditor: View {
    @EnvironmentObject var chatData: ChatData
    @FocusState private var focusedField: Field?
    @AppStorage("apiToken") var apiToken = UserDefaults.standard.apiToken

    enum Field {
        case textEditor
        case placeholder
    }

    var body: some View {
        VStack(spacing: 0) {
            if apiToken.isEmpty {
                NavigationLink {
                    Settings()
                } label: {
                    HStack {
                        Text("Set your API key first")
                        Image(systemName: "chevron.right.circle")
                    }
                    .foregroundColor(Color("PrimaryColor"))
                    .frame(minHeight: 40)
                }
            }
            HStack {
                ZStack(alignment: .trailing) {
                    TextEditor(text: $chatData.typingMessage)
                        .textFieldStyle(.plain)
                        .scrollIndicators(.never)
                        .scrollContentBackground(.hidden)
                        .autocorrectionDisabled()
                        .accentColor(Color("PrimaryColor"))
                        .frame(maxHeight: 400)
                        .fixedSize(horizontal: false, vertical: true)
                        .focused($focusedField, equals: .textEditor)

                        .onAppear {
                            focusedField = .textEditor
                            setupKeyDownEvent()
                        }
                        .onChange(of: chatData.typingMessage) { _ in
                            focusedField = .textEditor
                        }

                    if !chatData.typingMessage.isEmpty {
                        Button(action: {
                            chatData.typingMessage = ""
                        }, label: {
                            Image(systemName: "xmark.circle")
                        })
                        .buttonStyle(.plain)
                        .padding(3)
                        .foregroundColor(Color("SecondaryFGColor").opacity(0.6))
                        .background(Color("TextEditorBGColor"))
                    }

                    if chatData.typingMessage.isEmpty {
                        TextField("Message", text: $chatData.typingMessage)
                            .accentColor(Color("PrimaryColor"))
                            .textFieldStyle(.plain)
                            .padding(.leading, 5)
                            .disabled(apiToken.isEmpty)
                            .focused($focusedField, equals: .placeholder)
                            .onAppear {
                                focusedField = .placeholder
                            }
                    }
                }
                .padding(.horizontal, 15)
                .frame(minHeight: 40)
                .background(Color("TextEditorBGColor"))
                .cornerRadius(20)
                .font(.system(size: 14))
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 5)

            // 快捷 SystemPrompt
            HStack {
                if let focusedPrompt = chatData.focusedPrompt {
                    HStack(spacing: 1) {
                        Image(systemName: "sparkles")
                        Text(focusedPrompt.name ?? "")
                    }
                    .font(.system(size: 12))
                    .padding(.horizontal, 10)
                    .frame(height: 26, alignment: .leading)
                    .foregroundColor(Color("PrimaryBGTextColor"))
                    .background(Color("PrimaryColor"))
                    .cornerRadius(13)
                    .onTapGesture {
                        togglePromptMode()
                    }
                    Spacer()
                } else {
                    NavigationLink {
                        Prompts()
                    } label: {
                        Image(systemName: "sparkles")
                            .foregroundColor(Color("SecondaryFGColor"))
                    }.buttonStyle(.plain)
                    ScrollView([.horizontal]) {
                        HStack(spacing: 10) {
                            ForEach(chatData.prompts) { prompt in
                                HStack {
                                    Text(prompt.name ?? "")
                                }
                                .padding(.horizontal, 10)
                                .font(.system(size: 12))
                                .frame(height: 26, alignment: .leading)
                                .foregroundColor(Color("SecondaryFGColor"))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 13)
                                        .stroke(Color("SecondaryFGColor"), lineWidth: 1)
                                )
                                .onTapGesture {
                                    sendMessage(prompt)
                                }
                                .simultaneousGesture(
                                    TapGesture(count: 2)
                                        .onEnded {
                                            togglePromptMode(prompt)
                                        }
                                )
                                .onLongPressGesture {
                                    togglePromptMode(prompt)
                                }
                            }
                        }
                    }
                    .scrollIndicators(.never)
                }
                // 提交按钮
                VStack {
                    Button(action: {
                        if chatData.isResponding {
                            chatData.isResponding = false
                        } else {
                            sendMessage(chatData.focusedPrompt)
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
            .padding(.vertical, 10)
            .overlay {
                if chatData.focusedPrompt != nil {
                    Text("Focus Mode")
                        .font(.system(size: 12))
                        .foregroundColor(Color("SecondaryFGColor"))
                }
            }
        }

        #if os(macOS)
        .padding(.bottom, 20)
        #endif
    }

    private func togglePromptMode(_ prompt: Prompt? = nil) {
        withAnimation {
            chatData.focusedPrompt = prompt
        }
        if prompt != nil {
            chatData.createNewConversation()
        }
    }

    private func sendMessage(_ prompt: Prompt? = nil) {
        guard !chatData.typingMessage.isEmpty else { return }
        Task {
            await chatData.fetchChatResult(chatData.typingMessage, prompt)
        }
    }

    private func isDisabled() -> Bool {
        return !chatData.isResponding && chatData.typingMessage.isEmpty
    }

    private func setupKeyDownEvent() {
        #if os(macOS)
            NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                if nsevent.keyCode == 36, !nsevent.modifierFlags.contains(.option) {
                    if !nsevent.modifierFlags.contains(.shift) {
                        sendMessage(chatData.focusedPrompt)
                    }
                }
                return nsevent
            }
        #endif
    }
}
