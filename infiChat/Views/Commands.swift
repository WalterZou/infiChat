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

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                #if os(macOS)
                    PopupHeader(
                        title: "Commands", extra: {
                            Button(action: { openSheet() }) {
                                Label("New Command", systemImage: "plus")
                            }.buttonStyle(.plain)
                        }
                    )
                #endif

                Picker("", selection: $commandsTab) {
                    Text("My Commands(\(appState.commands.count))").tag("myCommands")
                    Text("Command Library").tag("commandLibrary")
                }
                .pickerStyle(.segmented)

                if commandsTab == "myCommands" {
                    if appState.commands.count > 0 {
                        List {
                            ForEach(appState.commands) { command in
                                VStack {
                                    CommandItem(command: command)
                                    #if os(macOS)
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
                                    #else
                                        .onTapGesture {
                                                openSheet(command)
                                            }
                                    #endif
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

                    } else {
                        Spacer()
                        VStack(alignment: .center) {
                            Image(systemName: "sparkles").font(.system(size: 64)).padding(.bottom, 10)
                            Text("Import from Command Library \n or \n Add your own commands").multilineTextAlignment(.center)
                        }.foregroundColor(.textSubdued)
                        Spacer()
                    }
                } else {
                    CommandStore()
                }
            }
            .sheet(
                isPresented: $isShowingSheet
            ) {
                CommandEditView(selectedCommand: $selectedCommand)
            }
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: { openSheet() }) {
                        Label("New Command", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .navigation) {
                    Text("Commands").fontWeight(.bold)
                }
            }
            #endif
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
}

struct CommandsView_Previews: PreviewProvider {
    static var previews: some View {
        Commands().environmentObject(AppState())
    }
}
