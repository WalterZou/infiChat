//
//  CommandSearchPanel.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct CommandSearchPanel: View {
    @EnvironmentObject var appState: AppState
    @State var preSelectedCommandIndex: Int = 0
    private var showCommandPanel: Bool {
        withAnimation(.spring) {
            !appState.filteredCommands.isEmpty
        }
    }

    var body: some View {
        if showCommandPanel {
            ScrollViewReader { scroll in
                VStack(spacing: 0) {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.textSubdued)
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
                        Spacer()
                    }
                    .foregroundStyle(.textSubdued)
                    .font(.system(size: 12))
                    .padding(.horizontal, 15)
                    .padding(.vertical, 10)
                    .overlay(Rectangle().frame(height: 0.5).background(.borderSubdued.opacity(0.2)), alignment: .bottom)
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(0 ..< appState.filteredCommands.count, id: \.self) { index in
                                let command = appState.filteredCommands[index]
                                HStack(spacing: 10) {
                                    Text(command.icon ?? "✨").frame(width: 20)
                                    Text(command.name ?? "")
                                    Spacer()
                                }
                                .font(.system(size: 14))
                                .frame(height: 40, alignment: .leading)
                                .contentShape(Rectangle())
                                .buttonStyle(.borderless)
                                .padding(.horizontal, 20)
                                .foregroundStyle(.textBase)
                                #if os(iOS)
                                    .overlay(Rectangle().frame(height: 0.5).background(.borderSubdued.opacity(0.2)).padding(.leading, 50), alignment: .bottom)
                                #endif
                                    .onTapGesture(count: 2) {
                                        appState.setSelectedCommand(command, mode: .contextual)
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
                    }
                    .frame(height: min(160, CGFloat(appState.filteredCommands.count * 40)))
                    .scrollContentBackground(.hidden)
                    .scrollIndicators(.never)
                }
                .background(.ultraThinMaterial)
                .cornerRadius(tl: 15, tr: 15)
                .transition(.move(edge: .bottom))

                .onAppear {
                    #if os(iOS)
                        NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                            withAnimation {
                                appState.filteredCommands.removeAll()
                            }
                        }
                    #endif
                    #if os(macOS)
                        NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                            withAnimation {
                                let index = preSelectedCommandIndex < appState.filteredCommands.count ? preSelectedCommandIndex : 0
                                switch nsevent.keyCode {
                                case 125: // Down arrow key
                                    if index < appState.filteredCommands.count - 1 {
                                        preSelectedCommandIndex = index + 1
                                    } else {
                                        preSelectedCommandIndex = 0
                                    }

                                    scroll.scrollTo(appState.filteredCommands[index < appState.filteredCommands.count - 1 ? index + 1 : 0].id, anchor: .bottom)
                                    return nil

                                case 126: // Up arrow key
                                    if index > 0 {
                                        preSelectedCommandIndex = index - 1
                                    } else {
                                        preSelectedCommandIndex = appState.filteredCommands.count - 1
                                    }
                                    scroll.scrollTo(appState.filteredCommands[index > 0 ? index - 1 : appState.filteredCommands.count - 1].id, anchor: .bottom)
                                    return nil

                                case 36: // Enter key

                                    if !appState.filteredCommands.isEmpty {
                                        appState.setSelectedCommand(appState.filteredCommands[preSelectedCommandIndex])
                                        return nil
                                    } else {
                                        return nsevent
                                    }

                                case 53: // Escape key code
                                    appState.setSelectedCommand()
                                    return nil
                                case 48: // Tab key
                                    if !appState.filteredCommands.isEmpty {
                                        appState.setSelectedCommand(appState.filteredCommands[preSelectedCommandIndex], mode: .contextual)
                                        return nil
                                    } else {
                                        return nsevent
                                    }

                                default:
                                    return nsevent
                                }
                            }
                        }

                    #endif
                }
            }
        }
    }
}

#Preview {
    CommandSearchPanel(preSelectedCommandIndex: 0)
}
