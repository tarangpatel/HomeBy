// MainTabView.swift
// HomeBy — Root tab bar view

import SwiftUI

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos

    var body: some View {
        @Bindable var bindRouter = router

        TabView(selection: $bindRouter.selectedTab) {
            DashboardView()
                .environment(repos)
                .tabItem {
                    Label(AppTab.dashboard.rawValue, systemImage: AppTab.dashboard.icon)
                }
                .tag(AppTab.dashboard)

            ItemListView()
                .environment(repos)
                .tabItem {
                    Label(AppTab.items.rawValue, systemImage: AppTab.items.icon)
                }
                .tag(AppTab.items)

            BudgetView()
                .environment(repos)
                .tabItem {
                    Label(AppTab.budget.rawValue, systemImage: AppTab.budget.icon)
                }
                .tag(AppTab.budget)

            SavingTipsView()
                .environment(repos)
                .tabItem {
                    Label(AppTab.tips.rawValue, systemImage: AppTab.tips.icon)
                }
                .tag(AppTab.tips)
        }
        .tint(HBColor.primary)
    }
}
