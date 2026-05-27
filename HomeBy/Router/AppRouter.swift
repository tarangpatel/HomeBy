// AppRouter.swift
// HomeBy
// Central NavigationPath-based router for MVVM-Router pattern.

import SwiftUI

// MARK: - Routes

enum AppRoute: Hashable {
    case dashboard
    case itemList
    case addItem
    case editItem(UUID)
    case itemDetail(UUID)
    case budget
    case savingTips
    case tipDetail(UUID)
    case onboarding
    case settings
}

// MARK: - Tab

enum AppTab: String, CaseIterable, Identifiable {
    case dashboard   = "Home"
    case items       = "My List"
    case budget      = "Budget"
    case tips        = "Save Money"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "house.fill"
        case .items:     return "list.bullet.clipboard.fill"
        case .budget:    return "chart.pie.fill"
        case .tips:      return "lightbulb.fill"
        }
    }
}

// MARK: - AppRouter

@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .dashboard
    var navigationPath = NavigationPath()
    var isShowingAddItem = false
    var isShowingBudgetSheet = false
    var isShowingOnboarding = false

    // Push a route onto the current stack
    func push(_ route: AppRoute) {
        navigationPath.append(route)
    }

    // Pop the top route
    func pop() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    // Pop to root
    func popToRoot() {
        navigationPath.removeLast(navigationPath.count)
    }

    // Navigate to tab and optionally push a route
    func navigate(to tab: AppTab, pushing route: AppRoute? = nil) {
        selectedTab = tab
        if let route { push(route) }
    }

    // Convenience: open the add item sheet from anywhere
    func presentAddItem() {
        isShowingAddItem = true
    }

    func presentBudgetSetup() {
        isShowingBudgetSheet = true
    }
}
