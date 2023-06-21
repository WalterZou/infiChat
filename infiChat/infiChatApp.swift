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

    var body: some Scene {
        WindowGroup {
            ChatView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
