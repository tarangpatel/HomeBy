// BudgetViewModel.swift
// HomeBy

import SwiftUI
import Observation

@MainActor
@Observable
final class BudgetViewModel {
    // MARK: - State
    var budget: HomeBudget?
    var items: [HouseItem] = []
    var isLoading = false
    var errorMessage: String?
    var monthlyAmountText = ""
    var isSaved = false

    // MARK: - Computed

    var monthlyBudget: Double { budget?.monthlyAmount ?? 0 }
    var annualBudget: Double  { monthlyBudget * 12 }
    var hasBudget: Bool       { monthlyBudget > 0 }

    var totalNeeded: Double {
        items.filter { !$0.isPurchased }.reduce(0) { $0 + $1.estimatedPrice }
    }
    var totalSpent: Double {
        items.filter { $0.isPurchased }.reduce(0) { $0 + ($1.actualPrice ?? $1.estimatedPrice) }
    }

    var remainingBudget: Double { annualBudget - totalNeeded }
    var isOverBudget: Bool      { hasBudget && remainingBudget < 0 }

    var progressValue: Double {
        guard annualBudget > 0 else { return 0 }
        return min(totalNeeded / annualBudget, 1.0)
    }

    var monthsToComplete: Int {
        guard monthlyBudget > 0 else { return 0 }
        let remaining = max(totalNeeded - totalSpent, 0)
        return Int(ceil(remaining / monthlyBudget))
    }

    var categoryBreakdown: [(ItemCategory, Double)] {
        var totals: [ItemCategory: Double] = [:]
        items.filter { !$0.isPurchased }.forEach {
            totals[$0.category, default: 0] += $0.estimatedPrice
        }
        return totals.sorted { $0.value > $1.value }.map { ($0.key, $0.value) }
    }

    var priorityBreakdown: [(Priority, Double)] {
        var totals: [Priority: Double] = [:]
        items.filter { !$0.isPurchased }.forEach {
            totals[$0.priority, default: 0] += $0.estimatedPrice
        }
        return totals.sorted { $0.key.sortOrder < $1.key.sortOrder }.map { ($0.key, $0.value) }
    }

    var monthlySavingsRequired: Double {
        guard monthsToComplete > 0 else { return 0 }
        return max(totalNeeded - totalSpent, 0) / Double(monthsToComplete)
    }

    // MARK: - Dependencies
    private let budgetRepo: BudgetRepositoryProtocol
    private let itemRepo: HouseItemRepositoryProtocol

    init(repos: RepositoryContainer) {
        self.budgetRepo = repos.budget
        self.itemRepo   = repos.items
    }

    // MARK: - Actions

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let b = budgetRepo.fetchBudget()
            async let i = itemRepo.fetchAll()
            budget = try await b
            items  = try await i
            monthlyAmountText = budget.map { String(Int($0.monthlyAmount)) } ?? ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveBudget() async {
        guard let amount = Double(monthlyAmountText), amount >= 0 else {
            errorMessage = "Please enter a valid monthly amount."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let b = budget ?? HomeBudget()
            b.monthlyAmount = amount
            try await budgetRepo.saveBudget(b)
            budget = b
            isSaved = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
