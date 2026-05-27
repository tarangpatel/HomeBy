// HomeBudget.swift
// HomeBy
// SwiftData model for the user's home budget.

import Foundation
import SwiftData

@Model
final class HomeBudget {
    var id: UUID
    var monthlyAmount: Double
    var currency: String
    var createdAt: Date
    var updatedAt: Date

    /// Rolling 12-month history: key = "YYYY-MM", value = amount spent
    var monthlySpend: [String: Double]

    init(
        id: UUID = UUID(),
        monthlyAmount: Double = 0,
        currency: String = "USD",
        monthlySpend: [String: Double] = [:]
    ) {
        self.id = id
        self.monthlyAmount = monthlyAmount
        self.currency = currency
        self.createdAt = Date()
        self.updatedAt = Date()
        self.monthlySpend = monthlySpend
    }

    // MARK: - Computed

    /// Total budgeted for a rolling 12 months
    var annualBudget: Double { monthlyAmount * 12 }

    /// Key for the current month "YYYY-MM"
    static var currentMonthKey: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM"
        return fmt.string(from: Date())
    }

    func recordSpend(_ amount: Double, month: String = HomeBudget.currentMonthKey) {
        monthlySpend[month, default: 0] += amount
        updatedAt = Date()
    }

    func totalSpentThisYear() -> Double {
        let cal = Calendar.current
        let year = cal.component(.year, from: Date())
        return monthlySpend.filter { $0.key.hasPrefix("\(year)") }.values.reduce(0, +)
    }
}
