//
//  HomeByApp.swift
//  HomeBy
//
//  Created by Tarang Patel on 2026-04-05.
//

import SwiftUI
import SwiftData

@main
struct HomeByApp: App {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    // MARK: - SwiftData container

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            HouseItem.self,
            HomeBudget.self,
            SavingTip.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    // MARK: - App-wide state

    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            AppRootView(hasSeenOnboarding: hasSeenOnboarding)
                .environment(router)
                .environment(
                    RepositoryContainer(modelContext: sharedModelContainer.mainContext)
                )
        }
        .modelContainer(sharedModelContainer)
    }
}

// MARK: - AppRootView

struct AppRootView: View {
    @Environment(AppRouter.self) private var router
    let hasSeenOnboarding: Bool

    var body: some View {
        if !hasSeenOnboarding {
            OnboardingView()
        } else {
            MainTabView()
        }
    }
}
