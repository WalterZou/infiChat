//
//  MessageEditorView.swift
//  infiChat
//
//  Created by Walter on 2023/6/19.
//
import PopupView
import SwiftUI
#if os(macOS)
    import AppKit
#endif

struct MessageEditor: View {
    @EnvironmentObject var appState: AppState
    @AppStorage("apiToken") var apiToken = UserDefaults.standard.apiToken
    @State private var showPromptShortcutTip: Bool = false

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
                .background(Capsule().stroke(.borderBase, lineWidth: 1))
                .cornerRadius(22)
            #if os(macOS)
                .font(.system(size: 14))
            #endif
            #if os(iOS)
            .overlay {
                if appState.typingMessage.isEmpty {
                    HStack {
                        Text("Message").foregroundColor(.textSubdued)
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
                    .foregroundColor(.white)
                    .background(.accent)
                    .cornerRadius(15)
                    .onTapGesture {
                        appState.togglePromptMode()
                    }

                } else {
                    Button {} label: {
                        Image(systemName: "sparkles")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(appState.prompts) { prompt in
                                HStack {
                                    Text(prompt.name ?? "")
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 10)
                                .font(.system(size: 12))
                                .frame(height: 28, alignment: .leading)
                                .foregroundColor(.secondary)
                                .hoverEffect()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(.borderBase, lineWidth: 1)
                                )
                                .onTapGesture(count: 2) {
                                    appState.togglePromptMode(prompt)
                                    impactFeedback()
                                }
                                .onTapGesture {
                                    if appState.typingMessage.isEmpty {
                                        showPromptShortcutTip.toggle()
                                    } else {
                                        appState.startGenerateing(prompt)
                                    }
                                    impactFeedback()
                                }
                            }
                        }
                        .padding(1)
                    }
                    .frame(height: 30)
                    .scrollContentBackground(.hidden)
                    .scrollIndicators(.never)
                }

                // 提交按钮
                Spacer()
                if appState.isResponding {
                    LoadingSpinner()
                }
                Button(action: {
                    if appState.isResponding {
                        appState.stopGenerating()
                    } else {
                        appState.startGenerateing(appState.focusedPrompt)
                    }
                    impactFeedback()
                }, label: {
                    Image(systemName: appState.isResponding ? "stop.circle.fill" : "arrow.up.circle.fill")
                        .resizable()
                        .frame(width: 30, height: 30)
                        .foregroundColor(.accentColor)
                })
                .buttonStyle(.plain)
                .disabled(isDisabled())
            }
            .padding(.vertical, 10)
            .overlay {
                if appState.focusedPrompt != nil {
                    Text("Focus Mode")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .popup(isPresented: $showPromptShortcutTip) {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Tap to start generating with prompt.\n Double-tap to enter the focus mode.")
                }
                .padding(15)
                .background(LinearGradient(colors: [.blue, .accentColor], startPoint: .bottomLeading, endPoint: .topTrailing))
                .foregroundColor(.white)
                .cornerRadius(5)
            } customize: {
                $0
                    .type(.floater(verticalPadding: 100))
                    .animation(.interactiveSpring)
                    .closeOnTap(true)
                    .isOpaque(true)
            }
        }
        .padding(.horizontal, 15)
        #if os(macOS)
            .padding(.top, 15)
            .overlay(Rectangle().frame(width: nil, height: 0.5, alignment: .top).foregroundColor(.borderBase), alignment: .top)
        #else
            .padding(.top, 5)
        #endif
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
                            appState.startGenerateing(appState.focusedPrompt)
                            return nil
                        }
                    }
                }
                return nsevent
            }

        #endif
    }
}
