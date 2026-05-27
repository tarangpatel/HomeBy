// OnboardingView.swift
// HomeBy

import SwiftUI

struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
}

struct OnboardingView: View {
    @Environment(AppRouter.self) private var router
    @State private var currentPage = 0
    @State private var showBudgetSetup = false
    @State private var budgetText = ""
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "house.fill",
            title: "Welcome to HomeBy",
            subtitle: "Your personal home improvement planner.\nTrack every purchase, service & repair in one place.",
            color: HBColor.primary
        ),
        OnboardingPage(
            icon: "list.bullet.clipboard.fill",
            title: "Build Your Home List",
            subtitle: "Add appliances, services, repairs & seasonal tasks. Attach photos, links & estimated costs.",
            color: HBColor.accent
        ),
        OnboardingPage(
            icon: "chart.pie.fill",
            title: "Track Your Budget",
            subtitle: "Set a monthly budget (or skip it). HomeBy shows how long it'll take to cover everything.",
            color: Color(red: 0.35, green: 0.51, blue: 0.73)
        ),
        OnboardingPage(
            icon: "lightbulb.fill",
            title: "Smart Saving Tips",
            subtitle: "Personalised suggestions like skipping 2 coffees a week to reach your goals months sooner.",
            color: HBColor.warning
        ),
    ]

    var body: some View {
        ZStack {
            HBColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Pages
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        pageView(page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(maxHeight: .infinity)

                // Page indicator
                HStack(spacing: HBSpacing.sm) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPage ? HBColor.primary : HBColor.primaryLight)
                            .frame(width: i == currentPage ? 24 : 8, height: 8)
                            .animation(HBAnimation.springDefault, value: currentPage)
                    }
                }
                .padding(.bottom, HBSpacing.xl)

                // Actions
                VStack(spacing: HBSpacing.md) {
                    if currentPage < pages.count - 1 {
                        HBPrimaryButton("Next") {
                            withAnimation(HBAnimation.springDefault) { currentPage += 1 }
                        }
                        Button("Skip") {
                            finishOnboarding()
                        }
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textSecondary)
                    } else {
                        HBPrimaryButton("Set Monthly Budget", icon: "dollarsign.circle") {
                            showBudgetSetup = true
                        }
                        Button("Skip for Now") {
                            finishOnboarding()
                        }
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textSecondary)
                    }
                }
                .padding(.horizontal, HBSpacing.xl)
                .padding(.bottom, HBSpacing.huge)
            }
        }
        .sheet(isPresented: $showBudgetSetup) {
            budgetSetupSheet
        }
    }

    @ViewBuilder
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: HBSpacing.xxl) {
            Spacer()
            // Icon circle
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.12))
                    .frame(width: 160, height: 160)
                Circle()
                    .fill(page.color.opacity(0.20))
                    .frame(width: 120, height: 120)
                Image(systemName: page.icon)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(page.color)
            }
            .padding(.bottom, HBSpacing.lg)

            VStack(spacing: HBSpacing.md) {
                Text(page.title)
                    .font(HBFont.displaySmall)
                    .foregroundColor(HBColor.textPrimary)
                    .multilineTextAlignment(.center)
                Text(page.subtitle)
                    .font(HBFont.bodyLarge)
                    .foregroundColor(HBColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, HBSpacing.xl)
            }
            Spacer()
        }
    }

    private var budgetSetupSheet: some View {
        NavigationStack {
            VStack(spacing: HBSpacing.xxl) {
                VStack(spacing: HBSpacing.md) {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(HBColor.primary)
                    Text("Monthly Home Budget")
                        .font(HBFont.displaySmall)
                        .foregroundColor(HBColor.textPrimary)
                    Text("How much can you set aside each month for home improvements?")
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, HBSpacing.xxl)

                HStack(alignment: .center, spacing: HBSpacing.sm) {
                    Text("$")
                        .font(HBFont.moneyLarge)
                        .foregroundColor(HBColor.textSecondary)
                    TextField("0", text: $budgetText)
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

                Text("You can always change this later.")
                    .font(HBFont.labelLarge)
                    .foregroundColor(HBColor.textTertiary)

                Spacer()

                VStack(spacing: HBSpacing.md) {
                    HBPrimaryButton("Save Budget") {
                        finishOnboarding(budget: Double(budgetText))
                    }
                    Button("Skip") { finishOnboarding() }
                        .font(HBFont.bodyMedium)
                        .foregroundColor(HBColor.textSecondary)
                }
                .padding(.horizontal, HBSpacing.xl)
                .padding(.bottom, HBSpacing.huge)
            }
            .background(HBColor.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { finishOnboarding() }
                }
            }
        }
    }

    private func finishOnboarding(budget: Double? = nil) {
        hasSeenOnboarding = true
        showBudgetSetup = false
        router.isShowingOnboarding = false
    }
}

#Preview {
    OnboardingView()
        .environment(AppRouter())
}
