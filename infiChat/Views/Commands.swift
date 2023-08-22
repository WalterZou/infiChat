//
//  CommandsView.swift
//  infiChat
//
//  Created by Walter on 2023/7/11.
//

import SwiftUI

struct Commands: View {
    @EnvironmentObject var appState: AppState
    @State private var isShowingSheet = false
    @State private var selectedCommand: Command? = nil
    @State private var commandName = ""
    @State private var commandContent = ""
    @State private var sheetTitle = "New Command"
    @State private var commandsTab = "myCommands"
    @State var featuredCommands: [FeaturedCommand] = []
    @AppStorage("showCreateChatconfirmationDialog") var showCreateChatconfirmationDialog = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                PopupHeader(
                    title: "AI Commands", extra: {
                        Button(action: { openSheet() }) {
                            Label("New Command", systemImage: "plus")
                        }.buttonStyle(.plain)
                    }
                )
                #endif
                if commandsTab == "myCommands" {
                    if appState.commands.count > 0 {
                        List {
                            Section(header: Text("Search commands using @ in chat input box")) {
                                ForEach(appState.commands) { command in
                                    VStack {
                                        CommandItem(command: command)
                                            .contextMenu {
                                                Button {
                                                    openSheet(command)
                                                } label: {
                                                    Label("Edit", systemImage: "square.and.pencil")
                                                }
                                                Button {
                                                    deleteCommandById(command.id!)
                                                } label: {
                                                    Label("Delete", systemImage: "trash")
                                                }
                                            }
                                            .onTapGesture {
                                                appState.setSelectedCommand(command, isNewChat: true)
                                                appState.dismissUniSheet()
                                            }
                                    }
                                }
                                .onMove {
                                    appState.commands.move(fromOffsets: $0, toOffset: $1)
                                    saveCommandsOrder()
                                }
                                .onDelete { offsets in
                                    deleteCommandByOffsets(offsets)
                                }
                            }
                        }.frame(maxHeight: .infinity)
                    } else {
                        Spacer()
                        VStack(alignment: .center) {
                            Image(systemName: "sparkles").font(.system(size: 50)).padding(.bottom, 10)
                            Text("Import commands from the Command Store \n or create your own commands.")
                                .padding(.horizontal, 30)
                                .multilineTextAlignment(.center)
                                .font(.system(size: 12))
                        }.foregroundColor(.textSubdued)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(commandCategories, id: \.self) { category in

                            Section(header: Text(category)) {
                                ForEach(featuredCommands.filter { $0.category == category }) { command in
                                    CommandItem(featuredCommand: command)
                                }
                            }
                        }
                    }
                    .frame(maxHeight: .infinity)
                }

                Picker("", selection: $commandsTab) {
                    Text("My Commands(\(appState.commands.count))").tag("myCommands")
                    Text("Command Store(\(featuredCommands.count))").tag("commandLibrary")
                }
                .pickerStyle(.segmented)
                .padding(10)
                .background(.backgroundSecondary)
            }
            .sheet(
                isPresented: $isShowingSheet
            ) {
                CommandEditView(selectedCommand: $selectedCommand)
            }
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: { openSheet() }) {
                        Label("New Command", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("AI Commands").fontWeight(.bold)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: {
                        appState.dismissUniSheet()
                    }, label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.ultraThinMaterial).font(.system(size: 14))
                    })
                }
            }
            #endif
        }
        .onAppear {
            loadCommandStore()
        }
        #if os(macOS)
        .background(.ultraThinMaterial)
        .cornerRadius(tl: 15, tr: 15)
        #endif
    }

    func openSheet(_ command: Command? = nil) {
        selectedCommand = command
        sheetTitle = (selectedCommand != nil) ? "Edit Command" : "New Command"
        isShowingSheet = true
    }

    func deleteCommandByOffsets(_ offsets: IndexSet) {
        let indices = Array(offsets)
        let deletedCommands = indices.map { appState.commands[$0] }

        for command in deletedCommands {
            if let id = command.id {
                appState.store.deleteCommand(id)
            }
        }

        appState.commands.remove(atOffsets: offsets)
        saveCommandsOrder()
    }

    func deleteCommandById(_ id: UUID) {
        if let index = appState.commands.firstIndex(where: { $0.id == id }) {
            appState.store.deleteCommand(id)
            appState.commands.remove(at: index)
            saveCommandsOrder()
        }
    }

    func saveCommandsOrder() {
        let commandsOrder = appState.commands.compactMap { $0.id }
        UserDefaults.standard.commandsOrder = commandsOrder
    }

    var commandCategories: [String] {
        return Array(Set(featuredCommands.map { $0.category })).sorted()
    }

    func loadCommandStore() {
        let pathString = Bundle.main.path(forResource: "CommandStore", ofType: "json")
        if let path = pathString {
            let url = URL(fileURLWithPath: path)

            do {
                let data = try Data(contentsOf: url)

                let decoder = JSONDecoder()
                DispatchQueue.main.async {
                    do {
                        featuredCommands = try decoder.decode([FeaturedCommand].self, from: data)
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

struct CommandsView_Previews: PreviewProvider {
    static var previews: some View {
        Commands().environmentObject(AppState())
    }
}
