// SavingTipsView.swift
// HomeBy

import SwiftUI

struct SavingTipsView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos
    @State private var vm: SavingTipsViewModel?
    @State private var expandedTipID: UUID?

    var body: some View {
        NavigationStack {
            Group {
                if let vm {
                    tipsContent(vm)
                } else {
                    HBLoadingView()
                }
            }
            .navigationTitle("Save Money")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarItems }
            .background(HBColor.background.ignoresSafeArea())
        }
        .task {
            let viewModel = SavingTipsViewModel(repos: repos)
            vm = viewModel
            await viewModel.load()
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            if let vm, vm.showSavedOnly {
                Button("All Tips") { vm.showSavedOnly = false }
                    .foregroundColor(HBColor.primary)
            } else {
                Button {
                    vm?.showSavedOnly = true
                } label: {
                    Label("Saved", systemImage: "bookmark.fill")
                        .foregroundColor(HBColor.primary)
                }
            }
        }
    }

    @ViewBuilder
    private func tipsContent(_ vm: SavingTipsViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: HBSpacing.xl) {
                // Savings potential banner
                savingsBanner(vm)
                    .padding(.horizontal, HBSpacing.lg)

                // Dynamic personalised tips
                if !vm.dynamicTips.isEmpty {
                    dynamicTipsSection(vm)
                }

                // Category filter chips
                categoryFilterChips(vm)

                // Tips list
                if vm.filteredTips.isEmpty {
                    HBEmptyState(
                        icon: vm.showSavedOnly ? "bookmark" : "lightbulb",
                        title: vm.showSavedOnly ? "No Saved Tips" : "No Tips Found",
                        message: vm.showSavedOnly ? "Bookmark tips to find them here." : "Try a different filter."
                    )
                } else {
                    VStack(spacing: HBSpacing.md) {
                        ForEach(vm.filteredTips) { tip in
                            tipCard(tip, vm: vm)
                        }
                    }
                    .padding(.horizontal, HBSpacing.lg)
                }

                Spacer(minLength: HBSpacing.huge)
            }
            .padding(.top, HBSpacing.md)
        }
        .refreshable { await vm.load() }
    }

    @ViewBuilder
    private func savingsBanner(_ vm: SavingTipsViewModel) -> some View {
        HStack(spacing: HBSpacing.lg) {
            ZStack {
                Circle()
                    .fill(HBColor.warning.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 24))
                    .foregroundColor(HBColor.warning)
            }
            VStack(alignment: .leading, spacing: HBSpacing.xs) {
                Text("Total Potential Savings")
                    .font(HBFont.labelLarge)
                    .foregroundColor(HBColor.textSecondary)
                HBMoneyText(vm.totalPotentialSavings, size: .medium, color: HBColor.warning)
                Text("per month if you apply all tips")
                    .font(HBFont.labelSmall)
                    .foregroundColor(HBColor.textTertiary)
            }
            Spacer()
            if vm.unreadCount > 0 {
                VStack {
                    Text("\(vm.unreadCount)")
                        .font(HBFont.headlineMedium)
                        .foregroundColor(HBColor.primary)
                    Text("New")
                        .font(HBFont.labelSmall)
                        .foregroundColor(HBColor.textSecondary)
                }
            }
        }
        .padding(HBSpacing.xl)
        .background(LinearGradient(
            colors: [HBColor.warning.opacity(0.08), HBColor.primary.opacity(0.04)],
            startPoint: .leading, endPoint: .trailing
        ))
        .cornerRadius(HBRadius.xl)
        .overlay(
            RoundedRectangle(cornerRadius: HBRadius.xl)
                .stroke(HBColor.warning.opacity(0.2), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func dynamicTipsSection(_ vm: SavingTipsViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HBSectionHeader("📍 Just For You")
                .padding(.horizontal, HBSpacing.lg)
            VStack(spacing: HBSpacing.sm) {
                ForEach(Array(vm.dynamicTips.enumerated()), id: \.offset) { _, tip in
                    HStack(alignment: .top, spacing: HBSpacing.md) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(HBColor.warning)
                            .padding(.top, 2)
                        Text(tip)
                            .font(HBFont.bodySmall)
                            .foregroundColor(HBColor.textPrimary)
                            .lineSpacing(3)
                    }
                    .padding(HBSpacing.md)
                    .background(HBColor.warning.opacity(0.06))
                    .cornerRadius(HBRadius.md)
                    .padding(.horizontal, HBSpacing.lg)
                }
            }
        }
    }

    @ViewBuilder
    private func categoryFilterChips(_ vm: SavingTipsViewModel) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: HBSpacing.sm) {
                // All chip
                Button {
                    vm.selectedCategory = nil
                } label: {
                    Text("All")
                        .font(HBFont.labelLarge)
                        .foregroundColor(vm.selectedCategory == nil ? .white : HBColor.textSecondary)
                        .padding(.horizontal, HBSpacing.md)
                        .padding(.vertical, HBSpacing.sm)
                        .background(vm.selectedCategory == nil ? HBColor.primary : HBColor.cardBg)
                        .cornerRadius(HBRadius.full)
                }
                ForEach(TipCategory.allCases) { cat in
                    Button {
                        vm.selectedCategory = vm.selectedCategory == cat ? nil : cat
                    } label: {
                        HStack(spacing: HBSpacing.xs) {
                            Image(systemName: cat.icon)
                                .font(.system(size: 12))
                            Text(cat.rawValue)
                                .font(HBFont.labelLarge)
                        }
                        .foregroundColor(vm.selectedCategory == cat ? .white : HBColor.textSecondary)
                        .padding(.horizontal, HBSpacing.md)
                        .padding(.vertical, HBSpacing.sm)
                        .background(vm.selectedCategory == cat ? HBColor.primary : HBColor.cardBg)
                        .cornerRadius(HBRadius.full)
                    }
                }
            }
            .padding(.horizontal, HBSpacing.lg)
        }
    }

    @ViewBuilder
    private func tipCard(_ tip: SavingTip, vm: SavingTipsViewModel) -> some View {
        let isExpanded = expandedTipID == tip.id

        VStack(alignment: .leading, spacing: 0) {
            // Header row
            Button {
                Task { await vm.markRead(tip) }
                withAnimation(HBAnimation.springDefault) {
                    expandedTipID = isExpanded ? nil : tip.id
                }
            } label: {
                HStack(spacing: HBSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(HBColor.warning.opacity(0.12))
                            .frame(width: 44, height: 44)
                        Image(systemName: tip.tipCategory.icon)
                            .font(.system(size: 18))
                            .foregroundColor(HBColor.warning)
                    }
                    VStack(alignment: .leading, spacing: HBSpacing.xs) {
                        HStack {
                            Text(tip.title)
                                .font(HBFont.headlineSmall)
                                .foregroundColor(HBColor.textPrimary)
                                .lineLimit(isExpanded ? nil : 1)
                            if !tip.isRead {
                                Circle()
                                    .fill(HBColor.primary)
                                    .frame(width: 8, height: 8)
                            }
                        }
                        HStack(spacing: HBSpacing.sm) {
                            HBBadge(text: tip.tipCategory.rawValue, color: HBColor.warning.opacity(0.7))
                            if tip.savingsAmount > 0 {
                                Text("Save \(HBFormatter.formatCurrency(tip.savingsAmount))/mo")
                                    .font(HBFont.labelMedium)
                                    .foregroundColor(HBColor.success)
                            }
                        }
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(HBColor.textTertiary)
                }
                .padding(HBSpacing.lg)
            }
            .buttonStyle(.plain)

            // Expanded body
            if isExpanded {
                Divider()
                    .padding(.horizontal, HBSpacing.lg)
                VStack(alignment: .leading, spacing: HBSpacing.md) {
                    Text(tip.body)
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textPrimary)
                        .lineSpacing(4)
                    HStack {
                        Spacer()
                        Button {
                            Task { await vm.toggleSaved(tip) }
                        } label: {
                            Label(
                                tip.isSaved ? "Saved" : "Save Tip",
                                systemImage: tip.isSaved ? "bookmark.fill" : "bookmark"
                            )
                            .font(HBFont.labelLarge)
                            .foregroundColor(tip.isSaved ? HBColor.primary : HBColor.textSecondary)
                        }
                    }
                }
                .padding(HBSpacing.lg)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .hbCardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: HBRadius.lg)
                .stroke(!tip.isRead ? HBColor.primary.opacity(0.3) : Color.clear, lineWidth: 1.5)
        )
    }
}
