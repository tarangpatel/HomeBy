// SavingTip.swift
// HomeBy
// SwiftData model for AI/rule-based saving tips shown to the user.

import Foundation
import SwiftData

enum TipCategory: String, Codable, CaseIterable, Identifiable {
    case lifestyle  = "Lifestyle"
    case shopping   = "Shopping"
    case energy     = "Energy"
    case diy        = "DIY"
    case seasonal   = "Seasonal"
    case budgeting  = "Budgeting"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .lifestyle:  return "cup.and.saucer.fill"
        case .shopping:   return "cart.fill"
        case .energy:     return "bolt.fill"
        case .diy:        return "screwdriver.fill"
        case .seasonal:   return "calendar"
        case .budgeting:  return "dollarsign.circle.fill"
        }
    }
}

@Model
final class SavingTip {
    var id: UUID
    var title: String
    var body: String
    var savingsAmount: Double       // estimated monthly savings
    var tipCategory: TipCategory
    var isRead: Bool
    var isSaved: Bool
    var createdAt: Date
    var relatedItemID: UUID?        // optional link to a HouseItem

    init(
        id: UUID = UUID(),
        title: String,
        body: String,
        savingsAmount: Double = 0,
        tipCategory: TipCategory = .budgeting,
        isRead: Bool = false,
        isSaved: Bool = false,
        relatedItemID: UUID? = nil
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.savingsAmount = savingsAmount
        self.tipCategory = tipCategory
        self.isRead = isRead
        self.isSaved = isSaved
        self.createdAt = Date()
        self.relatedItemID = relatedItemID
    }
}

// MARK: - Static Tip Library (seed data / fallback when offline)

extension SavingTip {
    static func makeSeedTips() -> [SavingTip] {
        [
            SavingTip(
                title: "Skip 2 Coffees a Week",
                body: "Cutting two café coffees weekly saves ~$40/month — enough to cover a gutter cleaning within 3 months.",
                savingsAmount: 40,
                tipCategory: .lifestyle
            ),
            SavingTip(
                title: "Buy Seasonal Items Off-Season",
                body: "AC units are 30–40% cheaper in October. Snow blowers drop in price in March. Plan ahead to save big.",
                savingsAmount: 120,
                tipCategory: .seasonal
            ),
            SavingTip(
                title: "Bundle Service Visits",
                body: "Ask your plumber/electrician to fix multiple items in one visit. You'll save the call-out fee (avg $75–$150).",
                savingsAmount: 100,
                tipCategory: .shopping
            ),
            SavingTip(
                title: "Switch to LED Bulbs",
                body: "Replacing 10 bulbs saves ~$75/year on electricity — small change, real money for your home fund.",
                savingsAmount: 6,
                tipCategory: .energy
            ),
            SavingTip(
                title: "DIY Basic Caulking",
                body: "Re-caulking windows and tubs yourself costs ~$15 in materials vs $150+ for a professional. Easy 30-min job.",
                savingsAmount: 135,
                tipCategory: .diy
            ),
            SavingTip(
                title: "Use a Price Tracker",
                body: "Add item links to your list and check back monthly. Prices on appliances fluctuate up to 25% year-round.",
                savingsAmount: 80,
                tipCategory: .budgeting
            ),
            SavingTip(
                title: "Cancel Unused Subscriptions",
                body: "The average household pays for 3–4 forgotten subscriptions (~$45/month). Redirect that to your home fund.",
                savingsAmount: 45,
                tipCategory: .budgeting
            ),
            SavingTip(
                title: "Shop During Holiday Sales",
                body: "Major appliances are cheapest during Memorial Day, Labor Day, and Black Friday. Time your big purchases.",
                savingsAmount: 200,
                tipCategory: .shopping
            ),
        ]
    }
}
