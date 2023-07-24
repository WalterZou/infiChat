//
//  infiChatApp.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import SwiftUI

@main
struct infiChatApp: App {
    let persistenceController = PersistenceController.shared
    @ObservedObject var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ChatView()
                .background(Color("PageBGColor"))
                .environmentObject(appState)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .onAppear {}
        }
    }
}
