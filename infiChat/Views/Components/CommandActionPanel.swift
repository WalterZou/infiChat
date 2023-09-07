//
//  CommandActionPanel.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct CommandActionPanel: View {
    @EnvironmentObject var appState: AppState
    @State var preSelectedCommandIndex: Int = 0

    var showCommandPanel: Bool {
        withAnimation {
            !appState.filteredCommands.isEmpty
        }
    }

    var showNoCommandTip: Bool {
        withAnimation {
            appState.commands.isEmpty && appState.typingMessage.hasPrefix("/")
        }
    }

    var body: some View {
        if showNoCommandTip {
            HStack {
                Text("No command found. Add a command to get started.")
                Spacer()
                Image(systemName: "chevron.right.circle")
                    .foregroundStyle(.textSubdued)
            }
            .foregroundStyle(.textSubdued)
            .font(.system(size: 12))
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .overlay(Divider().frame(height: 0.5).background(.borderSubdued), alignment: .bottom)
            .transition(.opacity)
            .onTapGesture {
                appState.uniSheetView = AnyView(
                    Commands()
                )
            }
        }
        if appState.showCommandPanel {
            if !appState.filteredCommands.isEmpty {
                VStack(spacing: 0) {
                    HStack {
                        #if os(macOS)
                            Text("Click or Enter↵ to use inline, Doubble-click or Tab⇥ to create a new chat with it.")
                        #else
                            Text("Tap to use inline, Doubble-tap to create a new chat with it as default command")
                        #endif
                        Spacer()
                        Image(systemName: "questionmark.circle")
                    }
                    .foregroundStyle(.textSubdued)
                    .font(.system(size: 12))
                    .padding(.horizontal, 15)
                    .padding(.vertical, 10)
                    .overlay(Divider().frame(height: 0.5).background(.borderSubdued), alignment: .bottom)
                    .transition(.opacity)
                    .onTapGesture {
                        appState.uniSheetView = AnyView(
                            AboutCommand()
                        )
                    }
                    ScrollViewReader { scroll in
                        ScrollView(.vertical) {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(0 ..< appState.filteredCommands.count, id: \.self) { index in
                                    let command = appState.filteredCommands[index]
                                    HStack(spacing: 10) {
                                        Text(command.icon ?? "✨").frame(width: 20)
                                        Text("/\(command.name ?? "")")
                                        Spacer()
                                    }
                                    .font(.system(size: 14))
                                    .frame(height: 40, alignment: .leading)
                                    .contentShape(Rectangle())
                                    .buttonStyle(.borderless)
                                    .padding(.horizontal, 20)
                                    .foregroundStyle(.textBase)
                                    #if os(iOS)
                                        .overlay(Divider().frame(height: 0.5).background(.borderNeutral).padding(.leading, 50), alignment: .bottom)
                                    #endif
                                        .onTapGesture(count: 2) {
                                            appState.setSelectedCommand(command, isNewChat: true)
                                        }
                                        .onTapGesture {
                                            appState.setSelectedCommand(command)
                                        }
                                    #if os(macOS)
                                        .background(index == preSelectedCommandIndex ? .accent.opacity(0.2) : .clear)
                                        .id(command.id)
                                        .onAppear {
                                            let index = preSelectedCommandIndex < appState.filteredCommands.count ? preSelectedCommandIndex : 0
                                            scroll.scrollTo(appState.filteredCommands[index].id, anchor: .bottom)
                                        }
                                    #endif
                                }
                            }
                            .onChange(of: appState.filteredCommands.count) { _ in
                                preSelectedCommandIndex = 0
                            }
                        }
                        .frame(height: min(160, CGFloat(appState.filteredCommands.count * 40)))
                        .padding(.vertical, 2)
                        .scrollContentBackground(.hidden)
                        .scrollIndicators(.never)
                        #if os(macOS)
                            .onAppear {
                                NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                                    withAnimation {
                                        let index = preSelectedCommandIndex < appState.filteredCommands.count ? preSelectedCommandIndex : 0
                                        switch nsevent.keyCode {
                                        case 125: // Down arrow key
                                            if !appState.filteredCommands.isEmpty {
                                                if index < appState.filteredCommands.count - 1 {
                                                    preSelectedCommandIndex = index + 1
                                                } else {
                                                    preSelectedCommandIndex = 0
                                                }
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 126: // Up arrow key
                                            if !appState.filteredCommands.isEmpty {
                                                if index > 0 {
                                                    preSelectedCommandIndex = index - 1
                                                } else {
                                                    preSelectedCommandIndex = appState.filteredCommands.count - 1
                                                }
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 36: // Enter key

                                            if !appState.filteredCommands.isEmpty {
                                                appState.setSelectedCommand(appState.filteredCommands[preSelectedCommandIndex])
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 53: // Escape key code
                                            if appState.showCommandPanel {
                                                withAnimation {
                                                    appState.showCommandPanel = false
                                                }
                                                return nil
                                            } else if appState.inlineCommand != nil {
                                                appState.setSelectedCommand(nil)
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 48: // Tab key
                                            if !appState.filteredCommands.isEmpty {
                                                appState.setSelectedCommand(appState.filteredCommands[preSelectedCommandIndex], isNewChat: true)
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        default:
                                            return nsevent
                                        }
                                    }
                                }
                            }
                            .onChange(of: preSelectedCommandIndex) { _ in
                                withAnimation {
                                    let id = appState.filteredCommands[preSelectedCommandIndex].id
                                    scroll.scrollTo(id, anchor: .bottom)
                                }
                            }
                        #endif
                    }
                }
                .background(.backgroundPrimary)
                .cornerRadius(tl: 15, tr: 15)
                .transition(.move(edge: .bottom))
            }
        }
    }
}

#Preview {
    CommandActionPanel(preSelectedCommandIndex: 0)
}
