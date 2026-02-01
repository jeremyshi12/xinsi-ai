//
//  XinsiApp.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/24.
//

import SwiftUI
import SwiftData

@main
struct XinsiApp: App {
    init() {
        // Increase URLCache size to prevent frequent purging
        // Memory: 50MB, Disk: 200MB
        let memoryCapacity = 50 * 1024 * 1024
        let diskCapacity = 200 * 1024 * 1024
        let cache = URLCache(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity, diskPath: "xinsi_cache")
        URLCache.shared = cache
    }

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
