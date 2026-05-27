// DesignSystem.swift
// HomeBy
// Unified design tokens: colors, typography, spacing, radius, shadows, animations.

import SwiftUI

// MARK: - Color Palette

extension Color {
    // Primary brand — warm terracotta / earthy home feel
    static let hbPrimary       = Color("hbPrimary",     bundle: nil)   // #E07B54
    static let hbPrimaryLight  = Color("hbPrimaryLight",bundle: nil)   // #F5C4AF
    static let hbPrimaryDark   = Color("hbPrimaryDark", bundle: nil)   // #B35530

    // Accent — sage green (nature, growth, home garden)
    static let hbAccent        = Color("hbAccent",      bundle: nil)   // #6B9E78
    static let hbAccentLight   = Color("hbAccentLight", bundle: nil)   // #B2D4BA

    // Neutrals
    static let hbBackground    = Color("hbBackground",  bundle: nil)   // #FAF7F4
    static let hbSurface       = Color("hbSurface",     bundle: nil)   // #FFFFFF
    static let hbCardBg        = Color("hbCardBg",      bundle: nil)   // #F2EDE8

    // Text
    static let hbTextPrimary   = Color("hbTextPrimary", bundle: nil)   // #1C1C1E
    static let hbTextSecondary = Color("hbTextSecondary",bundle: nil)  // #6E6E73
    static let hbTextTertiary  = Color("hbTextTertiary",bundle: nil)   // #AEAEB2

    // Semantic
    static let hbSuccess       = Color("hbSuccess",     bundle: nil)   // #34C759
    static let hbWarning       = Color("hbWarning",     bundle: nil)   // #FF9F0A
    static let hbError         = Color("hbError",       bundle: nil)   // #FF3B30
    static let hbInfo          = Color("hbInfo",        bundle: nil)   // #007AFF

    // Fallbacks (used directly when asset catalog colors not configured yet)
    static let hbPrimaryFallback      = Color(red: 0.878, green: 0.482, blue: 0.329)
    static let hbPrimaryLightFallback = Color(red: 0.961, green: 0.769, blue: 0.686)
    static let hbPrimaryDarkFallback  = Color(red: 0.702, green: 0.333, blue: 0.188)
    static let hbAccentFallback       = Color(red: 0.420, green: 0.620, blue: 0.471)
    static let hbAccentLightFallback  = Color(red: 0.698, green: 0.831, blue: 0.729)
    static let hbBackgroundFallback   = Color(red: 0.980, green: 0.969, blue: 0.957)
    static let hbSurfaceFallback      = Color.white
    static let hbCardBgFallback       = Color(red: 0.949, green: 0.929, blue: 0.910)
}

// Convenience – use these throughout the app so it works
// even before the asset catalog entries are populated.
struct HBColor {
    static let primary       = Color(red: 0.878, green: 0.482, blue: 0.329)
    static let primaryLight  = Color(red: 0.961, green: 0.769, blue: 0.686)
    static let primaryDark   = Color(red: 0.702, green: 0.333, blue: 0.188)
    static let accent        = Color(red: 0.420, green: 0.620, blue: 0.471)
    static let accentLight   = Color(red: 0.698, green: 0.831, blue: 0.729)
    static let background    = Color(red: 0.980, green: 0.969, blue: 0.957)
    static let surface       = Color.white
    static let cardBg        = Color(red: 0.949, green: 0.929, blue: 0.910)
    static let textPrimary   = Color(red: 0.110, green: 0.110, blue: 0.118)
    static let textSecondary = Color(red: 0.431, green: 0.431, blue: 0.451)
    static let textTertiary  = Color(red: 0.682, green: 0.682, blue: 0.698)
    static let success       = Color(red: 0.204, green: 0.780, blue: 0.349)
    static let warning       = Color(red: 1.000, green: 0.624, blue: 0.039)
    static let error         = Color(red: 1.000, green: 0.231, blue: 0.188)
    static let info          = Color(red: 0.000, green: 0.478, blue: 1.000)

    // Priority colors
    static func priorityColor(_ p: Priority) -> Color {
        switch p {
        case .urgent: return error
        case .high:   return warning
        case .medium: return primary
        case .low:    return accent
        }
    }

    // Category badge colors
    static func categoryColor(_ c: ItemCategory) -> Color {
        switch c {
        case .appliance:  return Color(red: 0.35, green: 0.51, blue: 0.73)
        case .cleaning:   return accentLight
        case .repair:     return warning
        case .renovation: return primary
        case .outdoor:    return accent
        case .safety:     return error
        case .seasonal:   return Color(red: 0.60, green: 0.40, blue: 0.80)
        case .other:      return textTertiary
        }
    }
}

// MARK: - Typography

struct HBFont {
    // Display
    static let displayLarge  = Font.system(size: 34, weight: .bold,   design: .rounded)
    static let displayMedium = Font.system(size: 28, weight: .bold,   design: .rounded)
    static let displaySmall  = Font.system(size: 22, weight: .bold,   design: .rounded)

    // Headline
    static let headlineLarge  = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let headlineMedium = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let headlineSmall  = Font.system(size: 15, weight: .semibold, design: .rounded)

    // Body
    static let bodyLarge  = Font.system(size: 17, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySmall  = Font.system(size: 13, weight: .regular, design: .default)

    // Label
    static let labelLarge  = Font.system(size: 13, weight: .medium, design: .default)
    static let labelMedium = Font.system(size: 11, weight: .medium, design: .default)
    static let labelSmall  = Font.system(size: 10, weight: .medium, design: .default)

    // Money / Numeric — tabular for alignment
    static let moneyLarge  = Font.system(size: 28, weight: .bold,     design: .rounded).monospacedDigit()
    static let moneyMedium = Font.system(size: 20, weight: .semibold, design: .rounded).monospacedDigit()
    static let moneySmall  = Font.system(size: 15, weight: .medium,   design: .rounded).monospacedDigit()
}

// MARK: - Spacing

struct HBSpacing {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 12
    static let lg:  CGFloat = 16
    static let xl:  CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    static let huge: CGFloat = 48
}

// MARK: - Corner Radius

struct HBRadius {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 12
    static let lg:  CGFloat = 16
    static let xl:  CGFloat = 20
    static let full: CGFloat = 999
}

// MARK: - Shadow

struct HBShadow {
    static func soft(_ view: some View) -> some View {
        view.shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
    static func medium(_ view: some View) -> some View {
        view.shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 4)
    }
    static func strong(_ view: some View) -> some View {
        view.shadow(color: Color.black.opacity(0.16), radius: 24, x: 0, y: 8)
    }
}

// MARK: - View Modifier helpers

extension View {
    func hbCardStyle() -> some View {
        self
            .background(HBColor.surface)
            .cornerRadius(HBRadius.lg)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    func hbSectionHeader() -> some View {
        self
            .font(HBFont.labelLarge)
            .foregroundColor(HBColor.textSecondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }
}

// MARK: - Animation

struct HBAnimation {
    static let springDefault  = Animation.spring(response: 0.4, dampingFraction: 0.7)
    static let springBouncy   = Animation.spring(response: 0.5, dampingFraction: 0.6)
    static let easeDefault    = Animation.easeInOut(duration: 0.25)
    static let easeQuick      = Animation.easeInOut(duration: 0.15)
}

// MARK: - Currency Formatter

struct HBFormatter {
    static let currency: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.maximumFractionDigits = 0
        return f
    }()

    static func formatCurrency(_ value: Double, locale: Locale = .current) -> String {
        currency.locale = locale
        return currency.string(from: NSNumber(value: value)) ?? "$\(Int(value))"
    }

    static let shortDate: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()
}
