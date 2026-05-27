// ItemListViewModel.swift
// HomeBy

import SwiftUI
import Observation

@MainActor
@Observable
final class ItemListViewModel {
    // MARK: - State
    var items: [HouseItem] = []
    var isLoading = false
    var errorMessage: String?
    var searchQuery = ""
    var selectedCategory: ItemCategory? = nil
    var selectedStatus: ItemStatus? = nil
    var selectedPriority: Priority? = nil
    var selectedSeason: Season? = nil
    var sortOption: SortOption = .dateAdded
    var showCompletedItems = false

    enum SortOption: String, CaseIterable, Identifiable {
        case dateAdded   = "Date Added"
        case priceHigh   = "Price: High"
        case priceLow    = "Price: Low"
        case priority    = "Priority"
        case name        = "Name"
        var id: String { rawValue }
    }

    // MARK: - Computed

    var filteredItems: [HouseItem] {
        var result = items

        // Search
        if !searchQuery.isEmpty {
            let q = searchQuery.lowercased()
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(q) ||
                $0.itemDescription.localizedCaseInsensitiveContains(q)
            }
        }
        // Filters
        if let cat = selectedCategory  { result = result.filter { $0.category == cat } }
        if let stat = selectedStatus   { result = result.filter { $0.status == stat } }
        if let pri = selectedPriority  { result = result.filter { $0.priority == pri } }
        if let sea = selectedSeason    { result = result.filter { $0.season == sea || $0.season == .any } }
        if !showCompletedItems         { result = result.filter { !$0.isPurchased } }

        // Sort
        switch sortOption {
        case .dateAdded:  result.sort { $0.createdAt > $1.createdAt }
        case .priceHigh:  result.sort { $0.estimatedPrice > $1.estimatedPrice }
        case .priceLow:   result.sort { $0.estimatedPrice < $1.estimatedPrice }
        case .priority:   result.sort { $0.priority.sortOrder < $1.priority.sortOrder }
        case .name:       result.sort { $0.name < $1.name }
        }
        return result
    }

    var totalFiltered: Double {
        filteredItems.filter { !$0.isPurchased }.reduce(0) { $0 + $1.estimatedPrice }
    }

    var categoryGroups: [(ItemCategory, [HouseItem])] {
        var grouped: [ItemCategory: [HouseItem]] = [:]
        filteredItems.forEach { grouped[$0.category, default: []].append($0) }
        return grouped.sorted { $0.key.rawValue < $1.key.rawValue }
    }

    var activeFiltersCount: Int {
        [selectedCategory != nil, selectedStatus != nil,
         selectedPriority != nil, selectedSeason != nil,
         showCompletedItems].filter { $0 }.count
    }

    // MARK: - Dependencies
    private let itemRepo: HouseItemRepositoryProtocol

    init(repos: RepositoryContainer) {
        self.itemRepo = repos.items
    }

    // MARK: - Actions

    func loadItems() async {
        isLoading = true
        defer { isLoading = false }
        do {
            items = try await itemRepo.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteItem(_ item: HouseItem) async {
        do {
            try await itemRepo.delete(item)
            items.removeAll { $0.id == item.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func togglePurchased(_ item: HouseItem) async {
        item.isPurchased.toggle()
        item.purchasedAt = item.isPurchased ? Date() : nil
        item.status = item.isPurchased ? .completed : .planned
        item.updatedAt = Date()
        try? await itemRepo.save(item)
        await loadItems()
    }

    func clearFilters() {
        selectedCategory = nil
        selectedStatus   = nil
        selectedPriority = nil
        selectedSeason   = nil
        searchQuery      = ""
    }
}
