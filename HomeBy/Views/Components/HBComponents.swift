// HBComponents.swift
// HomeBy
// Reusable SwiftUI components built on the design system.

import SwiftUI

// MARK: - Primary Button

struct HBPrimaryButton: View {
    let title: String
    let icon: String?
    let isLoading: Bool
    let action: () -> Void

    init(_ title: String, icon: String? = nil, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: HBSpacing.sm) {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    if let icon { Image(systemName: icon) }
                    Text(title)
                }
            }
            .font(HBFont.headlineMedium)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, HBSpacing.lg)
            .background(HBColor.primary)
            .cornerRadius(HBRadius.md)
        }
        .disabled(isLoading)
    }
}

// MARK: - Secondary Button

struct HBSecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: HBSpacing.sm) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(HBFont.headlineMedium)
            .foregroundColor(HBColor.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, HBSpacing.lg)
            .background(HBColor.primaryLight)
            .cornerRadius(HBRadius.md)
        }
    }
}

// MARK: - Badge

struct HBBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(HBFont.labelMedium)
            .foregroundColor(.white)
            .padding(.horizontal, HBSpacing.sm)
            .padding(.vertical, HBSpacing.xs)
            .background(color)
            .cornerRadius(HBRadius.full)
    }
}

// MARK: - Progress Ring

struct HBProgressRing: View {
    let progress: Double   // 0...1
    let size: CGFloat
    let lineWidth: CGFloat
    let color: Color
    let label: String?

    init(progress: Double, size: CGFloat = 80, lineWidth: CGFloat = 8, color: Color = HBColor.primary, label: String? = nil) {
        self.progress = min(max(progress, 0), 1)
        self.size = size
        self.lineWidth = lineWidth
        self.color = color
        self.label = label
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(HBAnimation.springDefault, value: progress)
            if let label {
                Text(label)
                    .font(HBFont.labelLarge)
                    .foregroundColor(HBColor.textPrimary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Money Display

struct HBMoneyText: View {
    let amount: Double
    let size: HBMoneySize
    let color: Color

    enum HBMoneySize { case large, medium, small }

    init(_ amount: Double, size: HBMoneySize = .medium, color: Color = HBColor.textPrimary) {
        self.amount = amount
        self.size = size
        self.color = color
    }

    var body: some View {
        Text(HBFormatter.formatCurrency(amount))
            .font(font)
            .foregroundColor(color)
    }

    private var font: Font {
        switch size {
        case .large:  return HBFont.moneyLarge
        case .medium: return HBFont.moneyMedium
        case .small:  return HBFont.moneySmall
        }
    }
}

// MARK: - Section Header

struct HBSectionHeader: View {
    let title: String
    let action: (() -> Void)?
    let actionLabel: String

    init(_ title: String, action: (() -> Void)? = nil, actionLabel: String = "See All") {
        self.title = title
        self.action = action
        self.actionLabel = actionLabel
    }

    var body: some View {
        HStack {
            Text(title)
                .font(HBFont.headlineMedium)
                .foregroundColor(HBColor.textPrimary)
            Spacer()
            if let action {
                Button(actionLabel, action: action)
                    .font(HBFont.bodyMedium)
                    .foregroundColor(HBColor.primary)
            }
        }
        .padding(.horizontal, HBSpacing.lg)
    }
}

// MARK: - Empty State

struct HBEmptyState: View {
    let icon: String
    let title: String
    let message: String
    let action: (() -> Void)?
    let actionLabel: String

    init(icon: String, title: String, message: String, action: (() -> Void)? = nil, actionLabel: String = "Get Started") {
        self.icon = icon
        self.title = title
        self.message = message
        self.action = action
        self.actionLabel = actionLabel
    }

    var body: some View {
        VStack(spacing: HBSpacing.xl) {
            Image(systemName: icon)
                .font(.system(size: 52))
                .foregroundColor(HBColor.primaryLight)
            VStack(spacing: HBSpacing.sm) {
                Text(title)
                    .font(HBFont.headlineLarge)
                    .foregroundColor(HBColor.textPrimary)
                Text(message)
                    .font(HBFont.bodyMedium)
                    .foregroundColor(HBColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, HBSpacing.xxl)
            }
            if let action {
                HBPrimaryButton(actionLabel, icon: "plus", action: action)
                    .padding(.horizontal, HBSpacing.xxxl)
            }
        }
        .padding(HBSpacing.huge)
    }
}

// MARK: - Loading State

struct HBLoadingView: View {
    let message: String

    init(_ message: String = "Loading…") {
        self.message = message
    }

    var body: some View {
        VStack(spacing: HBSpacing.lg) {
            ProgressView()
                .tint(HBColor.primary)
                .scaleEffect(1.4)
            Text(message)
                .font(HBFont.bodyMedium)
                .foregroundColor(HBColor.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Toast / Snackbar

struct HBToast: View {
    let message: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: HBSpacing.md) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(message)
                .font(HBFont.bodyMedium)
                .foregroundColor(HBColor.textPrimary)
        }
        .padding(HBSpacing.lg)
        .background(HBColor.surface)
        .cornerRadius(HBRadius.md)
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 4)
    }
}

// MARK: - Category Icon Chip

struct HBCategoryChip: View {
    let category: ItemCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: HBSpacing.xs) {
                Image(systemName: category.icon)
                    .font(.system(size: 18))
                Text(category.rawValue)
                    .font(HBFont.labelMedium)
            }
            .foregroundColor(isSelected ? .white : HBColor.textSecondary)
            .padding(.horizontal, HBSpacing.md)
            .padding(.vertical, HBSpacing.sm)
            .background(isSelected ? HBColor.categoryColor(category) : HBColor.cardBg)
            .cornerRadius(HBRadius.md)
        }
    }
}

// MARK: - Priority Pill

struct HBPriorityPill: View {
    let priority: Priority

    var body: some View {
        HStack(spacing: HBSpacing.xs) {
            Circle()
                .fill(HBColor.priorityColor(priority))
                .frame(width: 6, height: 6)
            Text(priority.rawValue)
                .font(HBFont.labelMedium)
                .foregroundColor(HBColor.priorityColor(priority))
        }
        .padding(.horizontal, HBSpacing.sm)
        .padding(.vertical, HBSpacing.xs)
        .background(HBColor.priorityColor(priority).opacity(0.12))
        .cornerRadius(HBRadius.full)
    }
}

// MARK: - Season Badge

struct HBSeasonBadge: View {
    let season: Season

    var body: some View {
        HStack(spacing: HBSpacing.xs) {
            Text(season.icon)
                .font(.system(size: 12))
            Text(season.rawValue)
                .font(HBFont.labelMedium)
                .foregroundColor(HBColor.textSecondary)
        }
        .padding(.horizontal, HBSpacing.sm)
        .padding(.vertical, HBSpacing.xs)
        .background(HBColor.cardBg)
        .cornerRadius(HBRadius.full)
    }
}

// MARK: - Stat Card

struct HBStatCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String
    let color: Color

    init(title: String, value: String, subtitle: String? = nil, icon: String, color: Color = HBColor.primary) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.color = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: HBSpacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.12))
                    .cornerRadius(HBRadius.sm)
                Spacer()
            }
            Text(value)
                .font(HBFont.moneyMedium)
                .foregroundColor(HBColor.textPrimary)
            Text(title)
                .font(HBFont.labelLarge)
                .foregroundColor(HBColor.textSecondary)
            if let subtitle {
                Text(subtitle)
                    .font(HBFont.labelSmall)
                    .foregroundColor(HBColor.textTertiary)
            }
        }
        .padding(HBSpacing.lg)
        .hbCardStyle()
    }
}

// MARK: - Segmented Picker Wrapper

struct HBSegmentedPicker<T: Hashable & RawRepresentable>: View where T.RawValue == String, T: CaseIterable, T.AllCases == [T] {
    let title: String
    @Binding var selection: T

    var body: some View {
        VStack(alignment: .leading, spacing: HBSpacing.sm) {
            if !title.isEmpty {
                Text(title)
                    .font(HBFont.labelLarge)
                    .foregroundColor(HBColor.textSecondary)
            }
            Picker(title, selection: $selection) {
                ForEach(T.allCases, id: \.self) { val in
                    Text(val.rawValue).tag(val)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}
