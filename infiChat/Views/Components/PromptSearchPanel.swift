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
        ScrollViewReader { scroll in
            VStack {
                if showPromptPanel {
                    VStack(spacing: 0) {
                        HStack {
                            if let selectedPrompt = appState.selectedPrompt {
                                HStack {
                                    Text(selectedPrompt.icon ?? "✨")
                                    Text(selectedPrompt.name ?? "")
                                }
                                .font(.system(size: 12))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
//                                .frame(height: 30, alignment: .leading)
                                .foregroundStyle(appState.promptMode == .contextless ? .accent : .white)
                                .background(appState.promptMode == .contextless ? .clear : .accent)
                                .cornerRadius(15)
                                .overlay(RoundedRectangle(cornerRadius: 15).stroke(.accent, lineWidth: 0.5))
                                .onTapGesture {
                                    appState.setSelectedPrompt()
                                }
                                Spacer()
                                HStack {
                                    Image(systemName: appState.promptMode == .contextless ? "circlebadge.2" : "circlebadge.2.fill")
                                        .foregroundStyle(.accent)
                                    Text(appState.promptMode == .contextless ? "Contextless Mode" : "Contextual Mode")
                                }
                                .foregroundStyle(.textSubdued)
                                .font(.system(size: 12))
                                .onLongPressGesture { appState.togglePromptMode() }
                                .onTapGesture {}

                            } else {
                                HStack {
                                    #if os(macOS)
                                        Text("Enter").background(.accent.opacity(0.2))
                                    #else
                                        Text("Tap").background(.accent.opacity(0.2))
                                    #endif
                                    Text(":Contextless Mode.")
                                    #if os(macOS)
                                        Text("Tab").background(.accent.opacity(0.2))
                                    #else
                                        Text("DoubbleTab").background(.accent.opacity(0.2))
                                    #endif
                                    Text(":Contextual Mode.")
                                }
                                .foregroundStyle(.textSubdued)
                                .font(.system(size: 12))
                            }
                        }
                        .font(.system(size: 12))
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .background(appState.filteredPrompts.isEmpty && appState.selectedPrompt != nil ? .backgroundPrimary : .clear)
                        Divider().frame(height: 0.5, alignment: .top).background(.borderSubdued)
                        if showPromptList {
                            ScrollView(.vertical) {
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(0 ..< appState.filteredPrompts.count, id: \.self) { index in
                                        let prompt = appState.filteredPrompts[index]
                                        HStack(alignment: .center) {
                                            Text(prompt.icon ?? "✨")
                                            Text(prompt.name ?? "")
                                            Spacer()
                                        }
                                        .font(.system(size: 14))
                                        .frame(height: 40, alignment: .leading)
                                        .contentShape(Rectangle())
                                        .buttonStyle(.borderless)
                                        .padding(.horizontal, 20)
                                        .foregroundStyle(.textBase)
                                        .onTapGesture(count: 2) {
                                            appState.setSelectedPrompt(prompt, mode: .contextual)
                                        }
                                        .onTapGesture {
                                            appState.setSelectedPrompt(prompt)
                                        }
                                        #if os(macOS)
                                        .buttonStyle(.plain)
                                        .background(index == preSelectedPromptIndex ? .accent.opacity(0.2) : .clear)
                                        .id(prompt.id)
                                        .onAppear {
                                            let index = preSelectedPromptIndex < appState.filteredPrompts.count ? preSelectedPromptIndex : 0
                                            scroll.scrollTo(appState.filteredPrompts[index].id, anchor: .bottom)
                                        }
                                        #endif
                                        #if os(iOS)
                                            Divider().frame(height: 0.5, alignment: .top).background(.borderSubdued.opacity(0.5)).padding(.leading, 15)
                                        #endif
                                    }
                                }
                            }
                            .frame(height: min(160, CGFloat(appState.filteredPrompts.count * 40)))
                            .scrollContentBackground(.hidden)
                            .scrollIndicators(.never)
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
            #if os(macOS)
            .onReceive(NotificationCenter.default.publisher(for: NSApplication.didUpdateNotification)) { _ in
                guard
                    let event = NSApp.currentEvent,
                    event.type == .keyDown
                else {
                    return
                }
                withAnimation {
                    let index = preSelectedPromptIndex < appState.filteredPrompts.count ? preSelectedPromptIndex : 0
                    switch event.keyCode {
                    case 125: // Down arrow key
                        if index < appState.filteredPrompts.count - 1 {
                            preSelectedPromptIndex = index + 1
                        } else {
                            preSelectedPromptIndex = 0
                        }

                        scroll.scrollTo(appState.filteredPrompts[index < appState.filteredPrompts.count - 1 ? index + 1 : 0].id, anchor: .bottom)

                    case 126: // Up arrow key
                        if index > 0 {
                            preSelectedPromptIndex = index - 1
                        } else {
                            preSelectedPromptIndex = appState.filteredPrompts.count - 1
                        }
                        scroll.scrollTo(appState.filteredPrompts[index > 0 ? index - 1 : appState.filteredPrompts.count - 1].id, anchor: .bottom)

                    case 36: // Enter key

                        if !appState.filteredPrompts.isEmpty {
                            appState.setSelectedPrompt(appState.filteredPrompts[preSelectedPromptIndex])
                        }

                    case 53: // Escape key code
                        appState.setSelectedPrompt()
                    case 48: // Tab key
                        if !appState.filteredPrompts.isEmpty {
                            appState.setSelectedPrompt(appState.filteredPrompts[preSelectedPromptIndex], mode: .contextual)
                        }

                    default:
                        break
                    }
                }
            }
            #endif
        }
    }
}

#Preview {
    PromptSearchPanel(preSelectedPromptIndex: 0)
}
