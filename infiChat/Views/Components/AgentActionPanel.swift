//
//  AgentActionPanel.swift
//  infiChat
//
//  Created by Walter on 2023/8/9.
//

import SwiftUI

struct AgentActionPanel: View {
    @EnvironmentObject var appState: AppState
    @State var preSelectedAgentIndex: Int = 0

    var showAgentPanel: Bool {
        withAnimation {
            !appState.filteredAgents.isEmpty
        }
    }

    var showNoAgentTip: Bool {
        withAnimation {
            appState.agents.isEmpty && appState.typingMessage.hasPrefix("@")
        }
    }

    var body: some View {
        if showNoAgentTip {
            HStack {
                Text("No agent found. Add a agent to get started.")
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
                    Agents()
                )
            }
        }
        if appState.showAgentPanel {
            if !appState.filteredAgents.isEmpty {
                VStack(spacing: 0) {
                    HStack {
                        #if os(macOS)
                            Text("Click or Enter↵ to use inline, Doubble-click or Tab⇥ to create a new chat with it.")
                        #else
                            Text("Tap to use inline, Doubble-tap to create a new chat with it as default agent")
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
                            AboutAgent()
                        )
                    }
                    ScrollViewReader { scroll in
                        ScrollView(.vertical) {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(0 ..< appState.filteredAgents.count, id: \.self) { index in
                                    let agent = appState.filteredAgents[index]
                                    HStack(spacing: 10) {
                                        Text(agent.icon ?? "✨").frame(width: 20)
                                        Text("@\(agent.name ?? "")")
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
                                            appState.setSelectedAgent(agent, isNewChat: true)
                                        }
                                        .onTapGesture {
                                            appState.setSelectedAgent(agent)
                                        }
                                    #if os(macOS)
                                        .background(index == preSelectedAgentIndex ? .accent.opacity(0.2) : .clear)
                                        .id(agent.id)
                                        .onAppear {
                                            let index = preSelectedAgentIndex < appState.filteredAgents.count ? preSelectedAgentIndex : 0
                                            scroll.scrollTo(appState.filteredAgents[index].id, anchor: .bottom)
                                        }
                                    #endif
                                }
                            }
                            .onChange(of: appState.filteredAgents.count) { _ in
                                preSelectedAgentIndex = 0
                            }
                        }
                        .frame(height: min(160, CGFloat(appState.filteredAgents.count * 40)))
                        .padding(.vertical, 2)
                        .scrollContentBackground(.hidden)
                        .scrollIndicators(.never)
                        #if os(macOS)
                            .onAppear {
                                NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { nsevent in
                                    withAnimation {
                                        let index = preSelectedAgentIndex < appState.filteredAgents.count ? preSelectedAgentIndex : 0
                                        switch nsevent.keyCode {
                                        case 125: // Down arrow key
                                            if !appState.filteredAgents.isEmpty {
                                                if index < appState.filteredAgents.count - 1 {
                                                    preSelectedAgentIndex = index + 1
                                                } else {
                                                    preSelectedAgentIndex = 0
                                                }
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 126: // Up arrow key
                                            if !appState.filteredAgents.isEmpty {
                                                if index > 0 {
                                                    preSelectedAgentIndex = index - 1
                                                } else {
                                                    preSelectedAgentIndex = appState.filteredAgents.count - 1
                                                }
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 36: // Enter key

                                            if !appState.filteredAgents.isEmpty {
                                                appState.setSelectedAgent(appState.filteredAgents[preSelectedAgentIndex])
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 53: // Escape key code
                                            if appState.showAgentPanel {
                                                withAnimation {
                                                    appState.showAgentPanel = false
                                                }
                                                return nil
                                            } else if appState.inlineAgent != nil {
                                                appState.setSelectedAgent(nil)
                                                return nil
                                            } else {
                                                return nsevent
                                            }

                                        case 48: // Tab key
                                            if !appState.filteredAgents.isEmpty {
                                                appState.setSelectedAgent(appState.filteredAgents[preSelectedAgentIndex], isNewChat: true)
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
                            .onChange(of: preSelectedAgentIndex) { _ in
                                withAnimation {
                                    let id = appState.filteredAgents[preSelectedAgentIndex].id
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
    AgentActionPanel(preSelectedAgentIndex: 0)
}
