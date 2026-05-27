// AddEditItemViewModel.swift
// HomeBy

import SwiftUI
import PhotosUI
import Observation

@MainActor
@Observable
final class AddEditItemViewModel {
    // MARK: - Form Fields
    var name = ""
    var itemDescription = ""
    var category: ItemCategory = .other
    var status: ItemStatus = .wishlist
    var priority: Priority = .medium
    var estimatedPriceText = ""
    var season: Season = .any
    var purchaseURL = ""
    var notes = ""
    var targetDate: Date = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    var hasTargetDate = false
    var reminderEnabled = false
    var reminderDate: Date = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()

    // Image
    var selectedPhoto: PhotosPickerItem?
    var imageData: Data?

    // MARK: - State
    var isLoading = false
    var isSaved = false
    var errorMessage: String?
    var validationErrors: [String] = []

    // MARK: - Editing mode
    var editingItem: HouseItem?
    var isEditing: Bool { editingItem != nil }

    // MARK: - Computed
    var estimatedPrice: Double { Double(estimatedPriceText) ?? 0 }
    var isFormValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var title: String { isEditing ? "Edit Item" : "Add Item" }

    // MARK: - Dependencies
    private let itemRepo: HouseItemRepositoryProtocol

    init(repos: RepositoryContainer, editingItem: HouseItem? = nil) {
        self.itemRepo = repos.items
        self.editingItem = editingItem
        if let item = editingItem { populateFields(from: item) }
    }

    // MARK: - Actions

    private func populateFields(from item: HouseItem) {
        name              = item.name
        itemDescription   = item.itemDescription
        category          = item.category
        status            = item.status
        priority          = item.priority
        estimatedPriceText = String(Int(item.estimatedPrice))
        season            = item.season
        purchaseURL       = item.purchaseURL ?? ""
        notes             = item.notes
        imageData         = item.imageData
        reminderEnabled   = item.reminderEnabled
        if let td = item.targetDate {
            targetDate    = td
            hasTargetDate = true
        }
        if let rd = item.reminderDate {
            reminderDate  = rd
        }
    }

    func loadImage() async {
        guard let photoItem = selectedPhoto else { return }
        do {
            imageData = try await photoItem.loadTransferable(type: Data.self)
        } catch {
            errorMessage = "Failed to load image."
        }
    }

    func save() async {
        validationErrors = []
        guard validate() else { return }
        isLoading = true
        defer { isLoading = false }

        let item = editingItem ?? HouseItem(name: name)
        item.name             = name.trimmingCharacters(in: .whitespaces)
        item.itemDescription  = itemDescription
        item.category         = category
        item.status           = status
        item.priority         = priority
        item.estimatedPrice   = estimatedPrice
        item.season           = season
        item.purchaseURL      = purchaseURL.isEmpty ? nil : purchaseURL
        item.notes            = notes
        item.imageData        = imageData
        item.targetDate       = hasTargetDate ? targetDate : nil
        item.reminderEnabled  = reminderEnabled
        item.reminderDate     = reminderEnabled ? reminderDate : nil
        item.updatedAt        = Date()

        do {
            try await itemRepo.save(item)
            isSaved = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func validate() -> Bool {
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            validationErrors.append("Item name is required.")
        }
        if estimatedPrice < 0 {
            validationErrors.append("Price cannot be negative.")
        }
        return validationErrors.isEmpty
    }
}
