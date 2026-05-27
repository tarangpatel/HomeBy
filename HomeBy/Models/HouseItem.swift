// HouseItem.swift
// HomeBy
// SwiftData model representing a home purchase or service item.

import Foundation
import SwiftData

// MARK: - Enums

enum ItemCategory: String, Codable, CaseIterable, Identifiable {
    case appliance   = "Appliance"
    case cleaning    = "Cleaning"
    case repair      = "Repair"
    case renovation  = "Renovation"
    case outdoor     = "Outdoor"
    case safety      = "Safety"
    case seasonal    = "Seasonal"
    case other       = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .appliance:  return "washer.fill"
        case .cleaning:   return "sparkles"
        case .repair:     return "wrench.and.screwdriver.fill"
        case .renovation: return "hammer.fill"
        case .outdoor:    return "leaf.fill"
        case .safety:     return "shield.fill"
        case .seasonal:   return "snowflake"
        case .other:      return "tag.fill"
        }
    }
}

enum ItemStatus: String, Codable, CaseIterable, Identifiable {
    case wishlist   = "Wishlist"
    case planned    = "Planned"
    case inProgress = "In Progress"
    case completed  = "Completed"

    var id: String { rawValue }
}

enum Season: String, Codable, CaseIterable, Identifiable {
    case spring = "Spring"
    case summer = "Summer"
    case fall   = "Fall"
    case winter = "Winter"
    case any    = "Any Season"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .spring: return "🌸"
        case .summer: return "☀️"
        case .fall:   return "🍂"
        case .winter: return "❄️"
        case .any:    return "🏠"
        }
    }

    /// Returns the best purchase window month range
    var bestBuyMonths: ClosedRange<Int> {
        switch self {
        case .spring: return 3...5
        case .summer: return 6...8
        case .fall:   return 9...11
        case .winter: return 12...2
        case .any:    return 1...12
        }
    }

    static var current: Season {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3...5:  return .spring
        case 6...8:  return .summer
        case 9...11: return .fall
        default:     return .winter
        }
    }
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low    = "Low"
    case medium = "Medium"
    case high   = "High"
    case urgent = "Urgent"

    var id: String { rawValue }

    var sortOrder: Int {
        switch self {
        case .urgent: return 0
        case .high:   return 1
        case .medium: return 2
        case .low:    return 3
        }
    }
}

// MARK: - SwiftData Model

@Model
final class HouseItem {
    var id: UUID
    var name: String
    var itemDescription: String
    var category: ItemCategory
    var status: ItemStatus
    var priority: Priority
    var estimatedPrice: Double
    var actualPrice: Double?
    var season: Season
    var imageData: Data?
    var purchaseURL: String?
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    var targetDate: Date?
    var isPurchased: Bool
    var purchasedAt: Date?
    var reminderEnabled: Bool
    var reminderDate: Date?

    // Computed helper (not persisted directly)
    @Transient var imageURL: URL? {
        guard let urlString = purchaseURL else { return nil }
        return URL(string: urlString)
    }

    init(
        id: UUID = UUID(),
        name: String,
        itemDescription: String = "",
        category: ItemCategory = .other,
        status: ItemStatus = .wishlist,
        priority: Priority = .medium,
        estimatedPrice: Double = 0,
        actualPrice: Double? = nil,
        season: Season = .any,
        imageData: Data? = nil,
        purchaseURL: String? = nil,
        notes: String = "",
        targetDate: Date? = nil,
        isPurchased: Bool = false,
        reminderEnabled: Bool = false,
        reminderDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.itemDescription = itemDescription
        self.category = category
        self.status = status
        self.priority = priority
        self.estimatedPrice = estimatedPrice
        self.actualPrice = actualPrice
        self.season = season
        self.imageData = imageData
        self.purchaseURL = purchaseURL
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
        self.targetDate = targetDate
        self.isPurchased = isPurchased
        self.reminderEnabled = reminderEnabled
        self.reminderDate = reminderDate
    }
}
