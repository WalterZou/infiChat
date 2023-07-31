//
//  MessageEditorView.swift
//  infiChat
//
//  Created by Walter on 2023/6/19.
//
import SwiftUI
#if os(macOS)
    import AppKit
#endif

struct MessageEditor: View {
    @EnvironmentObject var appState: AppState
    @AppStorage("apiToken") var apiToken = UserDefaults.standard.apiToken
    @State private var showCommandList: Bool = false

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
                    .foregroundColor(Color("AccentColor"))
                    .frame(minHeight: 44)
                }
            }

            TextEditor(text: $appState.typingMessage)
                .textFieldStyle(.plain)
                .scrollIndicators(.never)
                .scrollContentBackground(.hidden)
                .autocorrectionDisabled()
                .padding(.horizontal, 15)
            #if os(macOS)
                .padding(.vertical, 15)
            #else
                .padding(.vertical, 3)
            #endif
                .frame(minHeight: 44, maxHeight: 400)
                .fixedSize(horizontal: false, vertical: true)
                .background(.textEditorBG)
                .cornerRadius(22)
            #if os(macOS)
                .font(.system(size: 14))
            #endif
            #if os(iOS)
            .overlay {
                if appState.typingMessage.isEmpty {
                    HStack {
                        Text("Message").foregroundColor(.placeholder)
                        Spacer()
                    }
                    .padding(.leading, 20)
                    .font(.system(size: 14))
                }
            }
            #endif
            .onAppear {
                setupKeyDownEvent()
            }

            // 快捷 SystemPrompt
            HStack {
                if let focusedPrompt = appState.focusedPrompt {
                    HStack(spacing: 1) {
                        Image(systemName: "sparkles")
                        Text(focusedPrompt.name ?? "")
                    }
                    .font(.system(size: 12))
                    .padding(.horizontal, 10)
                    .frame(height: 30, alignment: .leading)
                    .foregroundColor(Color("AccentBGTextColor"))
                    .background(Color("AccentColor"))
                    .cornerRadius(15)
                    .onTapGesture {
                        togglePromptMode()
                    }

                } else {
                    Button {
                        withAnimation {
                            showCommandList = true
                        }
                    } label: {
                        Image(systemName: "sparkles")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)

                    HStack(spacing: 10) {
                        ForEach(appState.prompts) { prompt in
                            HStack {
                                Text(prompt.name ?? "")
                            }
                            .padding(.horizontal, 10)
                            .font(.system(size: 12))
                            .frame(height: 28, alignment: .leading)
                            .foregroundColor(.secondary)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(.secondary, lineWidth: 1)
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
                        }
                    }
                }
                // 提交按钮
                Spacer()
                VStack {
                    Button(action: {
                        if appState.isResponding {
                            stopRespond()
                        } else {
                            sendMessage(appState.focusedPrompt)
                        }
                    }, label: {
                        Image(systemName: appState.isResponding ? "stop.circle.fill" : "arrow.up.circle.fill")
                            .resizable()
                            .frame(width: 30, height: 30)
                            .foregroundColor(.accentColor)
                    })
                    .buttonStyle(.plain)
                    .disabled(isDisabled())
                    .keyboardShortcut(.defaultAction)
                }
            }
            .padding(.vertical, 10)
            .overlay {
                if appState.focusedPrompt != nil {
                    Text("Focus Mode")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 15)
        .padding(.top, 5)
        #if os(macOS)
            .padding(.bottom, 5)
        #endif
            .background(.pageBG)
    }

    private func togglePromptMode(_ prompt: Prompt? = nil) {
        withAnimation {
            appState.focusedPrompt = prompt
        }
        if prompt != nil {
            appState.createNewConversation()
        }
        impactFeedback()
    }

    private func sendMessage(_ prompt: Prompt? = nil) {
        guard !appState.isResponding else { return }
        guard !appState.typingMessage.isEmpty else { return }
        Task {
            await appState.fetchChatResult(appState.typingMessage, prompt)
        }
    }

    private func stopRespond() {
        Task {
            await MainActor.run {
                appState.isResponding = false
            }
        }
    }

    private func isDisabled() -> Bool {
        return !appState.isResponding && appState.typingMessage.isEmpty
    }

    private func setupKeyDownEvent() {
        #if os(macOS)
            NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                if nsevent.keyCode == 36, !nsevent.modifierFlags.contains(.option) {
                    if !nsevent.modifierFlags.contains(.shift) {
                        let isCandidateWindow = NSApp.currentEvent?.characters == nil
                        let isReturnKeyFromCandidateWindow = nsevent.charactersIgnoringModifiers == "\r" && isCandidateWindow

                        if !isReturnKeyFromCandidateWindow {
                            sendMessage(appState.focusedPrompt)
                            return nil
                        }
                    }
                }
                return nsevent
            }

        #endif
    }
}
