//
//  iResearchApp.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

@main
struct iResearchApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
