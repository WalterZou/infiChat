//
//  PromptSearchPanel.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct PromptSearchPanel: View {
    @EnvironmentObject var appState: AppState
    @State var preSelectedPromptIndex: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, Color(.accent), .pink],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
                Text("Prompt").frame(height: 30)
                Spacer()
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
                }
            }
            .font(.system(size: 12))
            .padding(.horizontal, 15)
            .padding(.vertical, 5)
            .background(appState.filteredPrompts.isEmpty && appState.focusedPrompt != nil ? .backgroundPrimary : .clear)
            Divider().frame(height: 0.5, alignment: .top).background(.borderSubdued)

            if !appState.filteredPrompts.isEmpty {
                ScrollViewReader { scroll in
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(appState.filteredPrompts.indices, id: \.self) { index in
                                Button(action: {
                                    appState.focusedPrompt = appState.filteredPrompts[index]
                                    appState.typingMessage = ""
                                }) {
                                    HStack(alignment: .center) {
                                        Text(appState.filteredPrompts[index].name ?? "")
                                        Spacer()
                                    }
                                    .frame(height: 40)
                                    .font(.system(size: 14))
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .padding(.leading, 20)
                                #if os(macOS)
                                    .background(index == preSelectedPromptIndex ? .accent.opacity(0.2) : .clear)
                                    .id(appState.filteredPrompts[index].id)
                                #endif
//                                #if os(iOS)
//                                    Divider().frame(height: 0.5, alignment: .top).padding(.leading, 15).background(.borderSubdued)
//                                #endif
                            }
                        }
                        .padding(.vertical, 10)
                    }
                    .frame(height: min(180, CGFloat(appState.filteredPrompts.count * 40 + 20)))
                    .scrollContentBackground(.hidden)
                    .scrollIndicators(.never)
                    #if os(macOS)
                        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didUpdateNotification)) { _ in
                            guard
                                let event = NSApp.currentEvent,
                                event.type == .keyDown
                            else {
                                return
                            }
                            withAnimation {
                                let index = preSelectedPromptIndex
                                switch event.keyCode {
                                case 125: // Down arrow key
                                    if index < appState.filteredPrompts.count - 1 {
                                        preSelectedPromptIndex = index + 1
                                    } else {
                                        preSelectedPromptIndex = 0
                                    }
                                    scroll.scrollTo(appState.filteredPrompts[index].id, anchor: .bottom)

                                case 126: // Up arrow key
                                    if index > 0 {
                                        preSelectedPromptIndex = index - 1
                                    } else {
                                        preSelectedPromptIndex = appState.filteredPrompts.count - 1
                                    }
                                    scroll.scrollTo(appState.filteredPrompts[index].id, anchor: .bottom)

                                case 36: // Enter key

                                    if !appState.filteredPrompts.isEmpty {
                                        appState.focusedPrompt = appState.filteredPrompts[index]
                                        appState.filteredPrompts.removeAll()
                                        appState.typingMessage = ""
                                        preSelectedPromptIndex = 0
                                    }

                                case 53: // Escape key code
                                    appState.focusedPrompt = nil
                                    appState.typingMessage = ""
                                    preSelectedPromptIndex = 0

                                default:
                                    break
                                }
                            }
                        }
                    #endif
                }
            }
        }
        .background(.ultraThinMaterial)
        .transition(AnyTransition.opacity.combined(with: .offset(x: 0, y: -10)))
        .cornerRadius(tl: 15, tr: 15)
    }
}

#Preview {
    PromptSearchPanel(preSelectedPromptIndex: 0)
}
