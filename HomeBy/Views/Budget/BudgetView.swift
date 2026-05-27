// BudgetView.swift
// HomeBy

import SwiftUI

struct BudgetView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos
    @State private var vm: BudgetViewModel?
    @State private var editingBudget = false

    var body: some View {
        NavigationStack {
            Group {
                if let vm {
                    budgetContent(vm)
                } else {
                    HBLoadingView()
                }
            }
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarItems }
            .background(HBColor.background.ignoresSafeArea())
        }
        .task {
            let viewModel = BudgetViewModel(repos: repos)
            vm = viewModel
            await viewModel.load()
        }
        .sheet(isPresented: Bindable(router).isShowingBudgetSheet) {
            budgetEditSheet
                .onDisappear { Task { await vm?.load() } }
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                router.presentBudgetSetup()
            } label: {
                Image(systemName: "square.and.pencil")
                    .foregroundColor(HBColor.primary)
            }
        }
    }

    @ViewBuilder
    private func budgetContent(_ vm: BudgetViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: HBSpacing.xl) {
                // Hero budget card
                heroBudgetCard(vm)
                    .padding(.horizontal, HBSpacing.lg)

                // Timeline card
                timelineCard(vm)
                    .padding(.horizontal, HBSpacing.lg)

                // Category breakdown
                if !vm.categoryBreakdown.isEmpty {
                    categoryBreakdown(vm)
                }

                // Priority breakdown
                if !vm.priorityBreakdown.isEmpty {
                    priorityBreakdown(vm)
                }

                Spacer(minLength: HBSpacing.huge)
            }
            .padding(.top, HBSpacing.md)
        }
        .refreshable { await vm.load() }
    }

    @ViewBuilder
    private func heroBudgetCard(_ vm: BudgetViewModel) -> some View {
        VStack(spacing: HBSpacing.lg) {
            // Ring + numbers
            HStack(alignment: .center, spacing: HBSpacing.xl) {
                HBProgressRing(
                    progress: vm.progressValue,
                    size: 100,
                    lineWidth: 10,
                    color: vm.isOverBudget ? HBColor.error : HBColor.primary,
                    label: "\(Int(vm.progressValue * 100))%"
                )

                VStack(alignment: .leading, spacing: HBSpacing.md) {
                    budgetStat(
                        label: "Needed",
                        value: HBFormatter.formatCurrency(vm.totalNeeded),
                        color: HBColor.primary
                    )
                    budgetStat(
                        label: vm.hasBudget ? "Annual Budget" : "No Budget Set",
                        value: vm.hasBudget ? HBFormatter.formatCurrency(vm.annualBudget) : "—",
                        color: HBColor.textSecondary
                    )
                    budgetStat(
                        label: vm.isOverBudget ? "Over Budget" : "Available",
                        value: vm.hasBudget ? HBFormatter.formatCurrency(abs(vm.remainingBudget)) : "—",
                        color: vm.isOverBudget ? HBColor.error : HBColor.success
                    )
                }
                Spacer()
            }

            Divider()

            // Monthly summary
            HStack {
                VStack(alignment: .leading, spacing: HBSpacing.xs) {
                    Text("Monthly Budget")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.textSecondary)
                    if vm.hasBudget {
                        HBMoneyText(vm.monthlyBudget, size: .medium)
                    } else {
                        Button {
                            router.presentBudgetSetup()
                        } label: {
                            Text("Tap to Set Budget →")
                                .font(HBFont.headlineSmall)
                                .foregroundColor(HBColor.primary)
                        }
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: HBSpacing.xs) {
                    Text("Spent (Completed)")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.textSecondary)
                    HBMoneyText(vm.totalSpent, size: .medium, color: HBColor.success)
                }
            }
        }
        .padding(HBSpacing.xl)
        .hbCardStyle()
    }

    @ViewBuilder
    private func budgetStat(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(HBFont.labelSmall)
                .foregroundColor(HBColor.textTertiary)
            Text(value)
                .font(HBFont.moneySmall)
                .foregroundColor(color)
        }
    }

    @ViewBuilder
    private func timelineCard(_ vm: BudgetViewModel) -> some View {
        VStack(alignment: .leading, spacing: HBSpacing.md) {
            Text("Savings Timeline")
                .font(HBFont.headlineMedium)
                .foregroundColor(HBColor.textPrimary)

            if vm.hasBudget && vm.monthsToComplete > 0 {
                HStack(spacing: HBSpacing.xl) {
                    timelineStat(
                        icon: "calendar.badge.clock",
                        label: "Months Remaining",
                        value: "\(vm.monthsToComplete)"
                    )
                    timelineStat(
                        icon: "dollarsign.arrow.circlepath",
                        label: "Monthly Needed",
                        value: HBFormatter.formatCurrency(vm.monthlySavingsRequired)
                    )
                }
                .frame(maxWidth: .infinity)

                // Visual month bar
                let months = min(vm.monthsToComplete, 24)
                let cols = min(months, 12)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: cols), spacing: 4) {
                    ForEach(0..<months, id: \.self) { i in
                        let progress = Double(i) / Double(months)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(progress < vm.progressValue ? HBColor.primary : HBColor.primaryLight)
                            .frame(height: 8)
                    }
                }
            } else if !vm.hasBudget {
                VStack(spacing: HBSpacing.md) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 32))
                        .foregroundColor(HBColor.primaryLight)
                    Text("Set a monthly budget to see your timeline")
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textSecondary)
                        .multilineTextAlignment(.center)
                    HBSecondaryButton("Set Budget", icon: "dollarsign.circle") {
                        router.presentBudgetSetup()
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("🎉 All items are within your annual budget!")
                    .font(HBFont.bodyMedium)
                    .foregroundColor(HBColor.success)
            }
        }
        .padding(HBSpacing.xl)
        .hbCardStyle()
    }

    @ViewBuilder
    private func timelineStat(icon: String, label: String, value: String) -> some View {
        VStack(spacing: HBSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(HBColor.primary)
            Text(value)
                .font(HBFont.moneyMedium)
                .foregroundColor(HBColor.textPrimary)
            Text(label)
                .font(HBFont.labelMedium)
                .foregroundColor(HBColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func categoryBreakdown(_ vm: BudgetViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HBSectionHeader("By Category")
                .padding(.bottom, -HBSpacing.sm)
            VStack(spacing: HBSpacing.sm) {
                ForEach(vm.categoryBreakdown, id: \.0) { cat, amount in
                    let fraction = vm.totalNeeded > 0 ? amount / vm.totalNeeded : 0
                    HStack(spacing: HBSpacing.md) {
                        Image(systemName: cat.icon)
                            .font(.system(size: 14))
                            .foregroundColor(HBColor.categoryColor(cat))
                            .frame(width: 28, height: 28)
                            .background(HBColor.categoryColor(cat).opacity(0.12))
                            .cornerRadius(HBRadius.xs)
                        Text(cat.rawValue)
                            .font(HBFont.bodySmall)
                            .foregroundColor(HBColor.textPrimary)
                        GeometryReader { geo in
                            HStack(spacing: 0) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(HBColor.categoryColor(cat))
                                    .frame(width: geo.size.width * fraction, height: 8)
                                Spacer(minLength: 0)
                            }
                        }
                        .frame(height: 8)
                        Spacer()
                        HBMoneyText(amount, size: .small)
                    }
                    .padding(.horizontal, HBSpacing.lg)
                }
            }
            .padding(.vertical, HBSpacing.md)
            .background(HBColor.surface)
            .cornerRadius(HBRadius.lg)
            .shadow(color: .black.opacity(0.04), radius: 6)
            .padding(.horizontal, HBSpacing.lg)
        }
    }

    @ViewBuilder
    private func priorityBreakdown(_ vm: BudgetViewModel) -> some View {
        VStack(spacing: HBSpacing.md) {
            HBSectionHeader("By Priority")
                .padding(.bottom, -HBSpacing.sm)
            HStack(spacing: HBSpacing.md) {
                ForEach(vm.priorityBreakdown, id: \.0) { priority, amount in
                    VStack(spacing: HBSpacing.sm) {
                        Circle()
                            .fill(HBColor.priorityColor(priority).opacity(0.15))
                            .frame(width: 56, height: 56)
                            .overlay(
                                Text(String(priority.rawValue.prefix(1)))
                                    .font(HBFont.headlineMedium)
                                    .foregroundColor(HBColor.priorityColor(priority))
                            )
                        Text(priority.rawValue)
                            .font(HBFont.labelSmall)
                            .foregroundColor(HBColor.textSecondary)
                        HBMoneyText(amount, size: .small, color: HBColor.priorityColor(priority))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(HBSpacing.lg)
            .background(HBColor.surface)
            .cornerRadius(HBRadius.lg)
            .shadow(color: .black.opacity(0.04), radius: 6)
            .padding(.horizontal, HBSpacing.lg)
        }
    }

    // MARK: - Budget Edit Sheet

    private var budgetEditSheet: some View {
        NavigationStack {
            VStack(spacing: HBSpacing.xxl) {
                VStack(spacing: HBSpacing.md) {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 52))
                        .foregroundColor(HBColor.primary)
                    Text("Monthly Home Budget")
                        .font(HBFont.displaySmall)
                        .foregroundColor(HBColor.textPrimary)
                    Text("How much can you set aside each month for your home?")
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, HBSpacing.xxl)

                if let vm {
                    HStack(alignment: .center, spacing: HBSpacing.sm) {
                        Text("$")
                            .font(HBFont.moneyLarge)
                            .foregroundColor(HBColor.textSecondary)
                        TextField("0", text: Binding(get: { vm.monthlyAmountText }, set: { vm.monthlyAmountText = $0 }))
                            .font(HBFont.moneyLarge)
                            .foregroundColor(HBColor.textPrimary)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 200)
                    }
                    .padding(HBSpacing.xl)
                    .background(HBColor.cardBg)
                    .cornerRadius(HBRadius.lg)
                    .padding(.horizontal, HBSpacing.xl)

                    if let monthVal = Double(vm.monthlyAmountText), monthVal > 0 {
                        Text("= \(HBFormatter.formatCurrency(monthVal * 12)) per year")
                            .font(HBFont.bodyMedium)
                            .foregroundColor(HBColor.textSecondary)
                    }
                }

                Spacer()

                if let vm {
                    VStack(spacing: HBSpacing.md) {
                        HBPrimaryButton("Save Budget", isLoading: vm.isLoading) {
                            Task {
                                await vm.saveBudget()
                                if vm.isSaved { router.isShowingBudgetSheet = false }
                            }
                        }
                        Button("Skip") { router.isShowingBudgetSheet = false }
                            .font(HBFont.bodyMedium)
                            .foregroundColor(HBColor.textSecondary)
                    }
                    .padding(.horizontal, HBSpacing.xl)
                    .padding(.bottom, HBSpacing.huge)
                }
            }
            .background(HBColor.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { router.isShowingBudgetSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
