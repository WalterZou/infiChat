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
    private var showPromptPanel: Bool {
        withAnimation(.spring) {
            !appState.filteredPrompts.isEmpty || appState.selectedPrompt != nil
        }
    }

    private var showPromptList: Bool {
        withAnimation {
            !appState.filteredPrompts.isEmpty
        }
    }

    var body: some View {
        if showPromptPanel {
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
                    Text("Prompt")
                    Spacer()
                    if let selectedPrompt = appState.selectedPrompt {
                        HStack(spacing: 1) {
                            Image(systemName: "sparkles")
                            Text(selectedPrompt.name ?? "")
                        }
                        .font(.system(size: 12))
                        .padding(.horizontal, 10)
                        .frame(height: 30, alignment: .leading)
                        .foregroundStyle(.white)
                        .background(.accent)
                        .cornerRadius(15)
                        .onTapGesture {
                            appState.togglePromptMode()
                        }
                    } else {
                        Text("Select one as system message").foregroundStyle(.textSubdued).font(.system(size: 12))
                    }
                }
                .font(.system(size: 12))
                .padding(.horizontal, 15)
                .frame(height: 40)
                .background(appState.filteredPrompts.isEmpty && appState.selectedPrompt != nil ? .backgroundPrimary : .clear)
                Divider().frame(height: 0.5, alignment: .top).background(.borderSubdued)

                if showPromptList {
                    ScrollViewReader { scroll in
                        ScrollView(.vertical) {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(appState.filteredPrompts.indices, id: \.self) { index in
                                    Button(action: {
                                        setSelectedPrompt(index)
                                    }) {
                                        HStack(alignment: .center) {
                                            Text(appState.filteredPrompts[index].name ?? "")
                                            Spacer()
                                            Text(appState.filteredPrompts[index].icon ?? "✨")
                                        }
                                        .frame(height: 40)
                                        .font(.system(size: 14))
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.borderless)
                                    .padding(.horizontal, 20)
                                    .foregroundStyle(.textBase)
                                    #if os(macOS)
                                        .buttonStyle(.plain)
                                        .background(index == preSelectedPromptIndex ? .accent.opacity(0.2) : .clear)
                                        .id(appState.filteredPrompts[index].id)
                                    #endif
                                    #if os(iOS)
                                        Divider().frame(height: 0.5, alignment: .top).background(.borderSubdued).padding(.leading, 15)
                                    #endif
                                }
                            }
                            .padding(.bottom, 10)
                        }
                        .frame(height: min(170, CGFloat(appState.filteredPrompts.count * 40 + 10)))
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
                                            setSelectedPrompt(index)
                                        }

                                    case 53: // Escape key code
                                        setSelectedPrompt()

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
            .transition(.move(edge: .bottom))
            .cornerRadius(tl: 15, tr: 15)
            .onAppear {
                #if os(iOS)
                    NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                        withAnimation {
                            appState.filteredPrompts.removeAll()
                        }
                    }
                #endif
            }
        }
    }

    func setSelectedPrompt(_ index: Int? = nil) {
        withAnimation {
            if let index = index {
                appState.selectedPrompt = appState.filteredPrompts[index]
            } else {
                appState.selectedPrompt = nil
            }
            appState.filteredPrompts.removeAll()
            appState.typingMessage = ""
            preSelectedPromptIndex = 0
        }
    }
}

#Preview {
    PromptSearchPanel(preSelectedPromptIndex: 0)
}
