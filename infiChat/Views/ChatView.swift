//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import AxisSheet
import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState
    @State private var sheetViewName: String = ""

    private let constants = ASConstant(
        axisMode: .bottom, size: 400,
        presentationMode: .hide,
        header: ASHeaderConstant(size: 50, cornerRadius: 20, backgroundColor: Color("ContentBGColor"))
    )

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
            #if os(iOS)
                VStack(spacing: 0) {
                    MessageList()
                    MessageEditor()
                }
                .background(Color("PageBGColor"))
                .toolbar {
                    ToolbarItem(placement: .automatic) {
                        Menu {
                            Button(action: {
                                appState.createNewConversation()
                            }) {
                                Label("NewChat", systemImage: "plus.bubble")
                            }

                            NavigationLink {
                                Prompts()
                            } label: {
                                Label("Prompts", systemImage: "sparkles")
                            }

                            NavigationLink {
                                ChatHistory()
                            } label: {
                                Label("History", systemImage: "clock.arrow.circlepath")
                            }

                            NavigationLink {
                                Settings()
                            } label: {
                                Label("Settings", systemImage: "gear")
                            }

                        } label: {
                            Image(systemName: "ellipsis")
                                .frame(width: 36, height: 36)
                                .background(Color("ContentBGColor").opacity(0.8))
                                .cornerRadius(5)
                        }
                    }
                }
            #endif
            #if os(macOS)
                ZStack {
                    VStack(spacing: 0) {
                        MessageList()
                        MessageEditor()
                    }
                    AxisSheet(
                        isPresented: sheetIsPresented(),
                        constants: constants,
                        header: {
                            HStack {
                                Text(sheetViewName).font(.system(size: 18))
                                Spacer()
                                Image(systemName: "xmark.circle.fill")
                                    .onTapGesture {
                                        sheetViewName = ""
                                    }
                            }
                            .padding(20)
                        },
                        content: {
                            VStack {
                                switch sheetViewName {
                                case "Prompts":
                                    Prompts()
                                case "ChatHistory":
                                    ChatHistory()
                                default:
                                    Settings()
                                }
                            }
                            .background(.ultraThinMaterial)
                        }
                    )
                }
                .background(Color("PageBGColor"))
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
        ChatView().environmentObject(AppState()).previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro Max"))
        ChatView().environmentObject(AppState()).environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "Macbook Pro 16"))
    }
}
