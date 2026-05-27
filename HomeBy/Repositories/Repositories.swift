// Repositories.swift
// HomeBy
// Repository protocol + Local (SwiftData) + Remote implementations.

import Foundation
import SwiftData

// MARK: - HouseItem Repository

@MainActor
protocol HouseItemRepositoryProtocol {
    func fetchAll() async throws -> [HouseItem]
    func fetch(byID id: UUID) async throws -> HouseItem?
    func save(_ item: HouseItem) async throws
    func delete(_ item: HouseItem) async throws
    func search(query: String) async throws -> [HouseItem]
}

// MARK: - Budget Repository

@MainActor
protocol BudgetRepositoryProtocol {
    func fetchBudget() async throws -> HomeBudget?
    func saveBudget(_ budget: HomeBudget) async throws
}

// MARK: - SavingTip Repository

@MainActor
protocol SavingTipRepositoryProtocol {
    func fetchTips() async throws -> [SavingTip]
    func markRead(_ tip: SavingTip) async throws
    func toggleSaved(_ tip: SavingTip) async throws
    func seedTipsIfNeeded() async throws
}

// MARK: - Local HouseItem Repository (SwiftData)

@MainActor
final class LocalHouseItemRepository: HouseItemRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAll() async throws -> [HouseItem] {
        let descriptor = FetchDescriptor<HouseItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func fetch(byID id: UUID) async throws -> HouseItem? {
        let descriptor = FetchDescriptor<HouseItem>(
            predicate: #Predicate { $0.id == id }
        )
        return try context.fetch(descriptor).first
    }

    func save(_ item: HouseItem) async throws {
        context.insert(item)
        try context.save()
    }

    func delete(_ item: HouseItem) async throws {
        context.delete(item)
        try context.save()
    }

    func search(query: String) async throws -> [HouseItem] {
        let lower = query.lowercased()
        let descriptor = FetchDescriptor<HouseItem>(
            predicate: #Predicate {
                $0.name.localizedStandardContains(lower) ||
                $0.itemDescription.localizedStandardContains(lower)
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
}

// MARK: - Local Budget Repository (SwiftData)

@MainActor
final class LocalBudgetRepository: BudgetRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchBudget() async throws -> HomeBudget? {
        let descriptor = FetchDescriptor<HomeBudget>(
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor).first
    }

    func saveBudget(_ budget: HomeBudget) async throws {
        // Ensure only one budget record
        let existing = try await fetchBudget()
        if existing == nil {
            context.insert(budget)
        }
        budget.updatedAt = Date()
        try context.save()
    }
}

// MARK: - Local SavingTip Repository (SwiftData)

@MainActor
final class LocalSavingTipRepository: SavingTipRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchTips() async throws -> [SavingTip] {
        let descriptor = FetchDescriptor<SavingTip>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func markRead(_ tip: SavingTip) async throws {
        tip.isRead = true
        try context.save()
    }

    func toggleSaved(_ tip: SavingTip) async throws {
        tip.isSaved.toggle()
        try context.save()
    }

    func seedTipsIfNeeded() async throws {
        let existing = try await fetchTips()
        guard existing.isEmpty else { return }
        for tip in SavingTip.makeSeedTips() {
            context.insert(tip)
        }
        try context.save()
    }
}

// MARK: - Remote HouseItem Repository (via APIClient)
// Wraps the real backend. Falls back gracefully when offline.

@MainActor
final class RemoteHouseItemRepository: HouseItemRepositoryProtocol {
    private let client: APIClientProtocol
    private let localRepo: HouseItemRepositoryProtocol

    init(client: APIClientProtocol,
         localRepo: HouseItemRepositoryProtocol) {
        self.client = client
        self.localRepo = localRepo
    }

    func fetchAll() async throws -> [HouseItem] {
        // Try remote; on failure fall back to local
        do {
            // NOTE: Uncomment when backend is ready.
            // let dtos: [HouseItemDTO] = try await client.send(APIRequest(path: "/items"))
            // return dtos.map(\.toModel)
            return try await localRepo.fetchAll()
        } catch {
            return try await localRepo.fetchAll()
        }
    }

    func fetch(byID id: UUID) async throws -> HouseItem? {
        try await localRepo.fetch(byID: id)
    }

    func save(_ item: HouseItem) async throws {
        try await localRepo.save(item)
    }

    func delete(_ item: HouseItem) async throws {
        try await localRepo.delete(item)
    }

    func search(query: String) async throws -> [HouseItem] {
        try await localRepo.search(query: query)
    }
}

// MARK: - Repository Container (Dependency Injection root)

@MainActor
@Observable
final class RepositoryContainer {
    let items: HouseItemRepositoryProtocol
    let budget: BudgetRepositoryProtocol
    let tips: SavingTipRepositoryProtocol

    init(modelContext: ModelContext) {
        let localItems = LocalHouseItemRepository(context: modelContext)
        self.items  = RemoteHouseItemRepository(client: APIClient.shared, localRepo: localItems)
        self.budget = LocalBudgetRepository(context: modelContext)
        self.tips   = LocalSavingTipRepository(context: modelContext)
    }

    // Preview / test initialiser with all-local repos
    static func local(modelContext: ModelContext) -> RepositoryContainer {
        RepositoryContainer(modelContext: modelContext)
    }
}
