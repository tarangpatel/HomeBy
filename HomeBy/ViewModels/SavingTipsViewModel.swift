// SavingTipsViewModel.swift
// HomeBy

import SwiftUI
import Observation

@MainActor
@Observable
final class SavingTipsViewModel {
    // MARK: - State
    var tips: [SavingTip] = []
    var items: [HouseItem] = []
    var budget: HomeBudget?
    var isLoading = false
    var errorMessage: String?
    var selectedCategory: TipCategory? = nil
    var showSavedOnly = false

    // MARK: - Computed

    var filteredTips: [SavingTip] {
        var result = tips
        if let cat = selectedCategory { result = result.filter { $0.tipCategory == cat } }
        if showSavedOnly              { result = result.filter { $0.isSaved } }
        return result
    }

    var totalPotentialSavings: Double {
        tips.reduce(0) { $0 + $1.savingsAmount }
    }

    var unreadCount: Int {
        tips.filter { !$0.isRead }.count
    }

    /// Dynamic tips generated from the user's actual item list
    var dynamicTips: [String] {
        var generated: [String] = []

        let totalNeeded = items.filter { !$0.isPurchased }.reduce(0.0) { $0 + $1.estimatedPrice }
        let monthly     = budget?.monthlyAmount ?? 0

        if totalNeeded > 0 && monthly > 0 {
            let coffeePerMonth: Double = 20 // 2 coffees/week
            let acceleratedMonths = totalNeeded / (monthly + coffeePerMonth)
            let normalMonths = totalNeeded / monthly
            let savedMonths = Int(normalMonths - acceleratedMonths)
            if savedMonths > 0 {
                generated.append("Skipping 2 coffees a week could help you finish your home list \(savedMonths) month(s) sooner!")
            }
        }

        // Season-based tip
        let currentSeason = Season.current
        let seasonItems = items.filter { $0.season == currentSeason && !$0.isPurchased }
        if !seasonItems.isEmpty {
            let names = seasonItems.prefix(2).map { $0.name }.joined(separator: " & ")
            generated.append("It's \(currentSeason.rawValue)! Great time to tackle \(names).")
        }

        // Urgency tip
        let urgentTotal = items.filter { $0.priority == .urgent && !$0.isPurchased }.reduce(0.0) { $0 + $1.estimatedPrice }
        if urgentTotal > 0 {
            generated.append("You have \(HBFormatter.formatCurrency(urgentTotal)) in urgent items. Consider delaying low-priority purchases to cover these first.")
        }

        return generated
    }

    // MARK: - Dependencies
    private let tipRepo: SavingTipRepositoryProtocol
    private let itemRepo: HouseItemRepositoryProtocol
    private let budgetRepo: BudgetRepositoryProtocol

    init(repos: RepositoryContainer) {
        self.tipRepo    = repos.tips
        self.itemRepo   = repos.items
        self.budgetRepo = repos.budget
    }

    // MARK: - Actions

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await tipRepo.seedTipsIfNeeded()
            async let t = tipRepo.fetchTips()
            async let i = itemRepo.fetchAll()
            async let b = budgetRepo.fetchBudget()
            tips   = try await t
            items  = try await i
            budget = try await b
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleSaved(_ tip: SavingTip) async {
        try? await tipRepo.toggleSaved(tip)
        if let idx = tips.firstIndex(where: { $0.id == tip.id }) {
            tips[idx].isSaved.toggle()
        }
    }

    func markRead(_ tip: SavingTip) async {
        try? await tipRepo.markRead(tip)
        if let idx = tips.firstIndex(where: { $0.id == tip.id }) {
            tips[idx].isRead = true
        }
    }
}
