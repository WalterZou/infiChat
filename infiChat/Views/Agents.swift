//
//  AgentsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//

import SwiftUI

struct Agents: View {
    @EnvironmentObject var appState: AppState
    @State private var isShowingSheet = false
    @State private var selectedAgent: Agent? = nil
    @State private var agentName = ""
    @State private var agentContent = ""
    @State private var sheetTitle = "New Agent"
    @State private var agentsTab = "myAgents"
    @State var featuredAgents: [FeaturedAgent] = []
    @AppStorage("showCreateChatconfirmationDialog") var showCreateChatconfirmationDialog = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                PopupHeader(
                    title: "AI Agents", extra: {
                        Button(action: { editAgent() }) {
                            Label("New Agent", systemImage: "plus")
                        }.buttonStyle(.plain)
                    }
                )
                #endif
                if agentsTab == "myAgents" {
                    if appState.agents.count > 0 {
                        List {
                            Section(header: Text("Search agents using / in chat input box")) {
                                ForEach(appState.agents) { agent in
                                    VStack {
                                        AgentItem(agent: agent, editAgent: editAgent)
                                            .contextMenu {
                                                Button {
                                                    editAgent(agent)
                                                } label: {
                                                    Label("Edit", systemImage: "square.and.pencil")
                                                }
                                                Button {
                                                    deleteAgentById(agent.id!)
                                                } label: {
                                                    Label("Delete", systemImage: "trash")
                                                }
                                            }
                                    }
                                }
                                .onMove {
                                    appState.agents.move(fromOffsets: $0, toOffset: $1)
                                    saveAgentsOrder()
                                }
                                .onDelete { offsets in
                                    deleteAgentByOffsets(offsets)
                                }
                            }
                        }
                        #if os(macOS)
                        .scrollIndicators(.never)
                        #endif
                    } else {
                        Spacer()
                        VStack(alignment: .center) {
                            Image(systemName: "sparkles").font(.system(size: 50)).padding(.bottom, 10)
                            Text("Import agents from the Marketplace \n or create your own agents.")
                                .padding(.horizontal, 30)
                                .multilineTextAlignment(.center)
                                .font(.system(size: 12))
                        }.foregroundColor(.textSubdued)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(agentCategories, id: \.self) { category in

                            Section(header: Text(category)) {
                                ForEach(featuredAgents.filter { $0.category == category }) { agent in
                                    AgentItem(featuredAgent: agent)
                                }
                            }
                        }
                    }
                }

                Picker("", selection: $agentsTab) {
                    Text("My Agents(\(appState.agents.count))").tag("myAgents")
                    Text("Marketplace(\(featuredAgents.count))").tag("marketplace")
                }
                .pickerStyle(.segmented)
                .padding(10)
                .background(.backgroundSecondary)
            }
            .onAppear {
                loadAgentStore()
                if appState.agents.isEmpty {
                    agentsTab = "marketplace"
                }
            }
            #if os(macOS)
            .background(.ultraThinMaterial)
            .cornerRadius(tl: 15, tr: 15)
            #endif
            .sheet(
                isPresented: $isShowingSheet
            ) {
                AgentEditView(selectedAgent: $selectedAgent)
            }
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: { editAgent() }) {
                        Label("New Agent", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("AI Agents").fontWeight(.bold)
                }
                ToolbarItem(placement: .confirmationAction) {
                    SheetDismissButton()
                }
            }
            #endif
        }
    }

    func editAgent(_ agent: Agent? = nil) {
        selectedAgent = agent
        sheetTitle = (selectedAgent != nil) ? "Edit Agent" : "New Agent"
        isShowingSheet = true
    }

    func deleteAgentByOffsets(_ offsets: IndexSet) {
        let indices = Array(offsets)
        let deletedAgents = indices.map { appState.agents[$0] }

        for agent in deletedAgents {
            if let id = agent.id {
                appState.store.deleteAgent(id)
            }
        }

        appState.agents.remove(atOffsets: offsets)
        saveAgentsOrder()
    }

    func deleteAgentById(_ id: UUID) {
        if let index = appState.agents.firstIndex(where: { $0.id == id }) {
            appState.store.deleteAgent(id)
            appState.agents.remove(at: index)
            saveAgentsOrder()
        }
    }

    func saveAgentsOrder() {
        let agentsOrder = appState.agents.compactMap { $0.id }
        UserDefaults.standard.agentsOrder = agentsOrder
    }

    var agentCategories: [String] {
        return Array(Set(featuredAgents.map { $0.category })).sorted()
    }

    func loadAgentStore() {
        let pathString = Bundle.main.path(forResource: "AgentStore", ofType: "json")
        if let path = pathString {
            let url = URL(fileURLWithPath: path)

            do {
                let data = try Data(contentsOf: url)

                let decoder = JSONDecoder()
                DispatchQueue.main.async {
                    do {
                        featuredAgents = try decoder.decode([FeaturedAgent].self, from: data)
                    } catch {
                        print("Decode Json Error")
                    }
                }
            } catch {
                print("Parse Data Error")
            }
        }
    }
}

struct AgentsView_Previews: PreviewProvider {
    static var previews: some View {
        Agents().environmentObject(AppState())
    }
}
