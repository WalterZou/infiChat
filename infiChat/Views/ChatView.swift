//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import PopupView
import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState
    @State private var sheetViewName: String = ""

    func sheetIsPresented() -> Binding<Bool> {
        Binding<Bool>(
            get: { !self.sheetViewName.isEmpty },
            set: { isPresented in
                if !isPresented {
                    self.sheetViewName = ""
                }
            }
        )
    }

    func toogleSheet(_ sheetViewName: String) {
        withAnimation {
            self.sheetViewName = sheetViewName == self.sheetViewName ? "" : sheetViewName
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                MessageList()
                MessageEditor()
            }
            .popup(isPresented: sheetIsPresented()) {
                switch sheetViewName {
                case "Prompts":
                    Prompts().background(.ultraThinMaterial)
                case "ChatHistory":
                    ChatHistory().background(.ultraThinMaterial)
                default:
                    Settings()
                        .background(.ultraThinMaterial)
                }
            } customize: {
                $0
                    .position(.bottom)
                    .dragToDismiss(true)
                    .animation(.smooth)
                    .closeOnTapOutside(true)
                    .isOpaque(true)
            }
            .background(.pageBG)
            #if os(iOS)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Menu {
                            Button(action: {
                                appState.createNewConversation()
                            }) {
                                Label("NewChat", systemImage: "plus.bubble")
                            }

                            Button(action: {
                                toogleSheet("Prompts")
                            }) {
                                Label("Prompts", systemImage: "sparkles")
                            }

                            Button(action: {
                                toogleSheet("ChatHistory")
                            }) {
                                Label("History", systemImage: "clock.arrow.circlepath")
                            }

                            Button(action: {
                                toogleSheet("Settings")
                            }) {
                                Label("Settings", systemImage: "gear")
                            }

                        } label: {
                            Image(systemName: "ellipsis")
                                .frame(width: 36, height: 36)
                                .background(.ultraThickMaterial)
                                .foregroundColor(.pageFG)
                                .cornerRadius(5)
                        }
                    }
                }

            #endif
            #if os(macOS)
            .frame(minWidth: 500, minHeight: 500)
            .toolbar {
                ToolbarItem {
                    Button(action: { appState.createNewConversation() }) {
                        Label("NewChat", systemImage: "plus.bubble")
                    }
                    .help("NewChat")
                }
                ToolbarItem {
                    Button(action: {
                        toogleSheet("Prompts")
                    }) {
                        Label("Prompts", systemImage: "sparkles")
                    }
                    .help("Prompts")
                }
                ToolbarItem {
                    Button(action: {
                        toogleSheet("ChatHistory")
                    }) {
                        Label("History", systemImage: "clock.arrow.circlepath")
                    }
                }
                ToolbarItem {
                    Button(action: {
                        toogleSheet("Settings")
                    }) {
                        Label("Settings", systemImage: "gear")
                    }
                }
            }
            #endif
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environmentObject(AppState()).environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
