//
//  number1App.swift
//  number1
//
//  Created by andriy kruglyanko on 10.09.2025.
//

import SwiftUI

@main
struct number1App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
