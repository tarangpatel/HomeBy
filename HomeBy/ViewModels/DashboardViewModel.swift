// DashboardViewModel.swift
// HomeBy

import SwiftUI
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    // MARK: - State
    var items: [HouseItem] = []
    var budget: HomeBudget?
    var tips: [SavingTip] = []
    var isLoading = false
    var errorMessage: String?
    var toastMessage: String?

    // MARK: - Computed

    var totalEstimated: Double {
        items.filter { !$0.isPurchased }.reduce(0) { $0 + $1.estimatedPrice }
    }

    var totalSpent: Double {
        items.filter { $0.isPurchased }.reduce(0) { $0 + ($1.actualPrice ?? $1.estimatedPrice) }
    }

    var monthlyBudget: Double { budget?.monthlyAmount ?? 0 }
    var annualBudget: Double  { monthlyBudget * 12 }
    var hasBudget: Bool       { monthlyBudget > 0 }

    var budgetProgress: Double {
        guard monthlyBudget > 0 else { return 0 }
        return min(totalEstimated / (monthlyBudget * 12), 1.0)
    }

    var urgentItems: [HouseItem] {
        items.filter { $0.priority == .urgent && !$0.isPurchased }
    }

    var currentSeasonItems: [HouseItem] {
        let current = Season.current
        return items.filter { ($0.season == current || $0.season == .any) && !$0.isPurchased }
    }

    var recentlyAdded: [HouseItem] {
        Array(items.prefix(3))
    }

    var featuredTip: SavingTip? {
        tips.first(where: { !$0.isRead }) ?? tips.first
    }

    var monthsToSave: Int {
        guard monthlyBudget > 0 && totalEstimated > 0 else { return 0 }
        return Int(ceil(totalEstimated / monthlyBudget))
    }

    var savingsNeededMessage: String {
        if hasBudget {
            if budgetProgress <= 1.0 {
                return "On track! Your annual budget covers your list."
            } else {
                let extra = totalEstimated - monthlyBudget * 12
                return "You need \(HBFormatter.formatCurrency(extra)) more than your annual budget."
            }
        } else {
            return "Add a monthly budget to see how fast you can save."
        }
    }

    // MARK: - Dependencies
    private let itemRepo: HouseItemRepositoryProtocol
    private let budgetRepo: BudgetRepositoryProtocol
    private let tipRepo: SavingTipRepositoryProtocol

    init(repos: RepositoryContainer) {
        self.itemRepo   = repos.items
        self.budgetRepo = repos.budget
        self.tipRepo    = repos.tips
    }

    // MARK: - Actions

    func loadAll() async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let fetchedItems  = itemRepo.fetchAll()
            async let fetchedBudget = budgetRepo.fetchBudget()
            async let fetchedTips   = tipRepo.fetchTips()
            items  = try await fetchedItems
            budget = try await fetchedBudget
            tips   = try await fetchedTips
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func seedTipsIfNeeded() async {
        try? await tipRepo.seedTipsIfNeeded()
        tips = (try? await tipRepo.fetchTips()) ?? []
    }

    func markTipRead(_ tip: SavingTip) async {
        try? await tipRepo.markRead(tip)
        if let idx = tips.firstIndex(where: { $0.id == tip.id }) {
            tips[idx].isRead = true
        }
    }
}
