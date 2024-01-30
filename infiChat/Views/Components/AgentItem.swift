//
//  AgentItem.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import SwiftUI

struct AgentItem: View {
    @EnvironmentObject var appState: AppState
    @State var agent: Agent? = nil
    @State var featuredAgent: FeaturedAgent? = nil
    @State var imported = false
    var editAgent: (_ agent: Agent?) -> Void = { _ in }
    var body: some View {
        HStack {
            if let agent = agent {
                Text(agent.icon ?? "✨").frame(width: 40).font(.system(size: 24))
                VStack(alignment: .leading) {
                    HStack {
                        Text(agent.name ?? "")
                        Spacer()
                    }
                    HStack {
                        Rectangle()
                            .frame(width: 4)
                            .foregroundColor(.borderSubdued)
                            .frame(height: 32)
                        Text(agent.content ?? "")
                            .lineLimit(2)
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(.textSubdued)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    editAgent(agent)
                }

                Text("Chat")
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .font(.system(size: 12))
                    .foregroundStyle(.textSubdued)
                    .onTapGesture {
                        appState.setSelectedAgent(agent, isNewChat: true)
                        appState.dismissUniSheet()
                    }
            }
            if let agent = featuredAgent {
                VStack {
                    Text(agent.icon).font(.system(size: 24))
                }
                .frame(width: 40)
                VStack(alignment: .leading, spacing: 5) {
                    Text(agent.name)
                    Text(agent.desc)
                        .foregroundColor(.textSubdued)
                        .font(.system(size: 12))
                }
                Spacer()
                Button(action: {
                    importAgent()
                }, label: {
                    Image(systemName: imported ? "checkmark.circle.fill" : "plus.circle")
                        .foregroundColor(.textSubdued)

                })
                .buttonStyle(.plain)
                .disabled(imported)
            }
        }
        .contentShape(Rectangle())
        #if os(macOS)
            .padding(10)
            .background(.backgroundPrimary)
            .cornerRadius(10)
        #endif
    }

    func importAgent() {
        if let agent = featuredAgent {
            let newAgent = appState.store.newAgent(name: agent.name, content: agent.content, icon: agent.icon)
            appState.agents.insert(newAgent, at: 0)
            imported = true
        }
    }
}
