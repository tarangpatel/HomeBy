// DashboardView.swift
// HomeBy

import SwiftUI

struct DashboardView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos
    @State private var vm: DashboardViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm {
                    dashboardContent(vm)
                } else {
                    HBLoadingView("Loading your home…")
                }
            }
            .navigationTitle("HomeBy 🏡")
            .navigationSubtitle(seasonGreeting)
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarContent }
            .background(HBColor.background.ignoresSafeArea())
        }
        .task {
            let viewModel = DashboardViewModel(repos: repos)
            vm = viewModel
            await viewModel.loadAll()
            await viewModel.seedTipsIfNeeded()
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            
            Button(action: {
                router.presentAddItem()
            }) {
                Image(systemName: "plus")
            }
            .buttonStyle(.plain)
            .foregroundColor(HBColor.primary)
        }
    }

    private var seasonGreeting: String {
        let season = Season.current
        switch season {
        case .spring: return "\(season.icon) Spring projects await"
        case .summer: return "\(season.icon) Summer is here"
        case .fall:   return "\(season.icon) Fall prep time"
        case .winter: return "\(season.icon) Winter home care"
        case .any:    return "🏠 Your home, your plans"
        }
    }

    @ViewBuilder
    private func dashboardContent(_ vm: DashboardViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: HBSpacing.xl, pinnedViews: []) {
                // Budget Banner
                budgetBanner(vm)
                    .padding(.horizontal, HBSpacing.lg)

                // Stats Row
                statsRow(vm)
                    .padding(.horizontal, HBSpacing.lg)

                // Urgent items
                if !vm.urgentItems.isEmpty {
                    urgentSection(vm)
                }

                // Current Season
                if !vm.currentSeasonItems.isEmpty {
                    seasonSection(vm)
                }

                // Featured Tip
                if let tip = vm.featuredTip {
                    featuredTipCard(tip, vm: vm)
                        .padding(.horizontal, HBSpacing.lg)
                }

                // Recent Items
                if !vm.recentlyAdded.isEmpty {
                    recentSection(vm)
                }

                Spacer(minLength: HBSpacing.huge)
            }
            .padding(.top, HBSpacing.md)
        }
        .refreshable { await vm.loadAll() }
        .sheet(isPresented: Bindable(router).isShowingAddItem) {
            AddEditItemView()
                .environment(repos)
        }
    }

    // MARK: - Sub-views

    @ViewBuilder
    private func budgetBanner(_ vm: DashboardViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: HBSpacing.xs) {
                    Text(vm.hasBudget ? "Annual Budget" : "Total to Save")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.textSecondary)
                    HBMoneyText(vm.hasBudget ? vm.annualBudget : vm.totalEstimated, size: .large)
                    Text(vm.savingsNeededMessage)
                        .font(HBFont.bodySmall)
                        .foregroundColor(vm.budgetProgress > 1 ? HBColor.error : HBColor.accent)
                        .lineLimit(2)
                }
                Spacer()
                HBProgressRing(
                    progress: vm.budgetProgress,
                    size: 72,
                    lineWidth: 7,
                    color: vm.budgetProgress > 1 ? HBColor.error : HBColor.primary,
                    label: vm.hasBudget ? "\(Int(vm.budgetProgress * 100))%" : nil
                )
            }

            if vm.hasBudget {
                ProgressView(value: vm.budgetProgress)
                    .tint(vm.budgetProgress > 1 ? HBColor.error : HBColor.primary)
                    .scaleEffect(x: 1, y: 1.5)
            } else {
                Button {
                    router.presentBudgetSetup()
                } label: {
                    Label("Set Monthly Budget", systemImage: "dollarsign.circle")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(HBSpacing.xl)
        .background(
            LinearGradient(
                colors: [HBColor.primary.opacity(0.08), HBColor.accent.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(HBRadius.xl)
        .overlay(
            RoundedRectangle(cornerRadius: HBRadius.xl)
                .stroke(HBColor.primary.opacity(0.12), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func statsRow(_ vm: DashboardViewModel) -> some View {
        HStack(spacing: HBSpacing.md) {
            HBStatCard(
                title: "Items",
                value: "\(vm.items.filter { !$0.isPurchased }.count)",
                subtitle: "Remaining",
                icon: "list.bullet",
                color: HBColor.primary
            )
            HBStatCard(
                title: "Spent",
                value: HBFormatter.formatCurrency(vm.totalSpent),
                subtitle: "Completed",
                icon: "checkmark.circle.fill",
                color: HBColor.success
            )
            HBStatCard(
                title: "Months",
                value: vm.monthsToSave > 0 ? "\(vm.monthsToSave)" : "—",
                subtitle: "to Finish",
                icon: "calendar",
                color: HBColor.info
            )
        }
    }

    @ViewBuilder
    private func urgentSection(_ vm: DashboardViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HBSectionHeader("🚨 Urgent", action: {
                router.navigate(to: .items)
            })
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: HBSpacing.md) {
                    ForEach(vm.urgentItems.prefix(5)) { item in
                        DashboardItemCard(item: item) {
                            router.navigate(to: .items, pushing: .itemDetail(item.id))
                        }
                    }
                }
                .padding(.horizontal, HBSpacing.lg)
            }
        }
    }

    @ViewBuilder
    private func seasonSection(_ vm: DashboardViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HBSectionHeader("\(Season.current.icon) \(Season.current.rawValue) Projects", action: {
                router.navigate(to: .items)
            })
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: HBSpacing.md) {
                    ForEach(vm.currentSeasonItems.prefix(5)) { item in
                        DashboardItemCard(item: item) {
                            router.navigate(to: .items, pushing: .itemDetail(item.id))
                        }
                    }
                }
                .padding(.horizontal, HBSpacing.lg)
            }
        }
    }

    @ViewBuilder
    private func featuredTipCard(_ tip: SavingTip, vm: DashboardViewModel) -> some View {
        Button {
            Task { await vm.markTipRead(tip) }
            router.navigate(to: .tips)
        } label: {
            HStack(spacing: HBSpacing.lg) {
                Image(systemName: tip.tipCategory.icon)
                    .font(.system(size: 24))
                    .foregroundColor(HBColor.warning)
                    .frame(width: 44, height: 44)
                    .background(HBColor.warning.opacity(0.12))
                    .cornerRadius(HBRadius.sm)

                VStack(alignment: .leading, spacing: HBSpacing.xs) {
                    Text("💡 Saving Tip")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.warning)
                    Text(tip.title)
                        .font(HBFont.headlineSmall)
                        .foregroundColor(HBColor.textPrimary)
                        .lineLimit(1)
                    Text("Save \(HBFormatter.formatCurrency(tip.savingsAmount))/mo • Tap to read")
                        .font(HBFont.labelMedium)
                        .foregroundColor(HBColor.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(HBColor.textTertiary)
                    .font(.system(size: 12, weight: .semibold))
            }
            .padding(HBSpacing.lg)
            .hbCardStyle()
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func recentSection(_ vm: DashboardViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HBSectionHeader("Recently Added", action: {
                router.navigate(to: .items)
            })
            VStack(spacing: HBSpacing.sm) {
                ForEach(vm.recentlyAdded) { item in
                    Button {
                        router.navigate(to: .items, pushing: .itemDetail(item.id))
                    } label: {
                        ItemRowView(item: item)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, HBSpacing.lg)
                }
            }
        }
    }
}

// MARK: - Dashboard Item Card

struct DashboardItemCard: View {
    let item: HouseItem
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: HBSpacing.sm) {
                // Image or icon
                if let data = item.imageData, let uiImg = UIImage(data: data) {
                    Image(uiImage: uiImg)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 140, height: 90)
                        .clipped()
                        .cornerRadius(HBRadius.sm)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: HBRadius.sm)
                            .fill(HBColor.categoryColor(item.category).opacity(0.12))
                            .frame(width: 140, height: 90)
                        Image(systemName: item.category.icon)
                            .font(.system(size: 28))
                            .foregroundColor(HBColor.categoryColor(item.category))
                    }
                }

                VStack(alignment: .leading, spacing: HBSpacing.xs) {
                    Text(item.name)
                        .font(HBFont.headlineSmall)
                        .foregroundColor(HBColor.textPrimary)
                        .lineLimit(2)
                    HBMoneyText(item.estimatedPrice, size: .small, color: HBColor.primary)
                }
                HBPriorityPill(priority: item.priority)
            }
            .frame(width: 140)
            .padding(HBSpacing.md)
            .hbCardStyle()
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    DashboardView()
        .environment(AppRouter())
}
