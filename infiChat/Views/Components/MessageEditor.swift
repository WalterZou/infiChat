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
    @State private var showCommandShortcutTip: Bool = false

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
                    .foregroundColor(.accentColor)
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
                .background(RoundedRectangle(cornerRadius: 22).stroke(.borderBase, lineWidth: 0.5))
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
                    .frame(minHeight: 44)
                    .font(.system(size: 14))
                }
            }
            #endif
            .onAppear {
                setupKeyDownEvent()
            }

            // 快捷 SystemCommand
            HStack {
                if let selectedCommand = appState.selectedCommand {
                    HStack(spacing: 1) {
                        Image(systemName: "sparkles")
                        Text(selectedCommand.name ?? "")
                    }
                    .font(.system(size: 12))
                    .padding(.horizontal, 10)
                    .frame(height: 30, alignment: .leading)
                    .foregroundColor(.white)
                    .background(.action)
                    .cornerRadius(15)
                    .onTapGesture {
                        appState.toggleCommandMode()
                    }

                } else {
                    Button {} label: {
                        Image(systemName: "sparkles")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(appState.commands) { command in
                                HStack {
                                    Text(command.name ?? "")
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 10)
                                .font(.system(size: 12))
                                .frame(height: 28, alignment: .leading)
                                .foregroundColor(.secondary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(.borderSubdued, lineWidth: 1)
                                )
                                .onTapGesture(count: 2) {
                                    appState.selectedCommand = command
                                    appState.toggleCommandMode()
                                    impactFeedback()
                                }
                                .onTapGesture {
                                    if appState.typingMessage.isEmpty {
                                        showCommandShortcutTip.toggle()
                                    } else {
                                        appState.startGenerating(command)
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
                        appState.startGenerating(appState.selectedCommand)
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
                if appState.selectedCommand != nil {
                    Text("Focus Mode")
                        .font(.system(size: 12))
                        .italic()
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 15)
        .padding(.top, 5)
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
                            appState.startGenerating(self.appState.selectedCommand)
                            return nil
                        }
                    }
                }
                return nsevent
            }

        #endif
    }
}
