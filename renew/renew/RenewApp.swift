//
//  renewApp.swift
//  renew
//
//  Created by Darmen Aussarbekov on 19.11.2026.
//

import SwiftUI
import SwiftData

@main
struct renewApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Subscription.self)
    }
}
