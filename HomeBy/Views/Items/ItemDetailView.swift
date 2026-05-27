// ItemDetailView.swift
// HomeBy

import SwiftUI

struct ItemDetailView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos
    @Environment(\.dismiss) private var dismiss

    let itemID: UUID
    @State private var item: HouseItem?
    @State private var showEdit = false
    @State private var showDeleteConfirm = false
    @State private var isLoading = false

    var body: some View {
        Group {
            if let item {
                detailContent(item)
            } else {
                HBLoadingView()
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarItems }
        .background(HBColor.background.ignoresSafeArea())
        .task { await loadItem() }
        .sheet(isPresented: $showEdit) {
            AddEditItemView(editingItemID: itemID)
                .environment(repos)
                .onDisappear { Task { await loadItem() } }
        }
        .confirmationDialog("Delete this item?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { Task { await deleteItem() } }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button { showEdit = true } label: {
                    Label("Edit", systemImage: "pencil")
                }
                Button(role: .destructive) { showDeleteConfirm = true } label: {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundColor(HBColor.primary)
            }
        }
    }

    @ViewBuilder
    private func detailContent(_ item: HouseItem) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero image
                if let data = item.imageData, let uiImg = UIImage(data: data) {
                    Image(uiImage: uiImg)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 240)
                        .clipped()
                } else {
                    ZStack {
                        LinearGradient(
                            colors: [HBColor.categoryColor(item.category).opacity(0.15), HBColor.background],
                            startPoint: .top, endPoint: .bottom
                        )
                        Image(systemName: item.category.icon)
                            .font(.system(size: 64))
                            .foregroundColor(HBColor.categoryColor(item.category).opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 160)
                }

                VStack(alignment: .leading, spacing: HBSpacing.xl) {
                    // Title + badges
                    VStack(alignment: .leading, spacing: HBSpacing.md) {
                        Text(item.name)
                            .font(HBFont.displaySmall)
                            .foregroundColor(HBColor.textPrimary)
                        HStack(spacing: HBSpacing.sm) {
                            HBPriorityPill(priority: item.priority)
                            HBSeasonBadge(season: item.season)
                            HBBadge(text: item.category.rawValue, color: HBColor.categoryColor(item.category))
                            if item.isPurchased {
                                HBBadge(text: "✓ Purchased", color: HBColor.success)
                            }
                        }
                        .flexibleWrap()
                    }
                    .padding(.horizontal, HBSpacing.lg)
                    .padding(.top, HBSpacing.lg)

                    // Price card
                    priceCard(item)
                        .padding(.horizontal, HBSpacing.lg)

                    // Description
                    if !item.itemDescription.isEmpty {
                        detailSection("Description") {
                            Text(item.itemDescription)
                                .font(HBFont.bodyMedium)
                                .foregroundColor(HBColor.textPrimary)
                                .lineSpacing(4)
                        }
                    }

                    // Details
                    detailSection("Details") {
                        DetailRow(label: "Status", value: item.status.rawValue)
                        DetailRow(label: "Category", value: item.category.rawValue)
                        DetailRow(label: "Season", value: "\(item.season.icon) \(item.season.rawValue)")
                        if let target = item.targetDate {
                            DetailRow(label: "Target Date", value: HBFormatter.shortDate.string(from: target))
                        }
                        if let purchased = item.purchasedAt {
                            DetailRow(label: "Purchased On", value: HBFormatter.shortDate.string(from: purchased))
                        }
                        DetailRow(label: "Added", value: HBFormatter.shortDate.string(from: item.createdAt))
                    }

                    // Notes
                    if !item.notes.isEmpty {
                        detailSection("Notes") {
                            Text(item.notes)
                                .font(HBFont.bodyMedium)
                                .foregroundColor(HBColor.textPrimary)
                                .lineSpacing(4)
                        }
                    }

                    // Purchase link
                    if let urlStr = item.purchaseURL, let url = URL(string: urlStr) {
                        detailSection("Purchase Link") {
                            Link(destination: url) {
                                HStack {
                                    Image(systemName: "link")
                                        .foregroundColor(HBColor.primary)
                                    Text(urlStr)
                                        .font(HBFont.bodySmall)
                                        .foregroundColor(HBColor.primary)
                                        .lineLimit(1)
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                        .foregroundColor(HBColor.textTertiary)
                                        .font(.system(size: 12))
                                }
                            }
                        }
                    }

                    // Mark purchased CTA
                    VStack(spacing: HBSpacing.sm) {
                        if !item.isPurchased {
                            HBPrimaryButton("Mark as Purchased ✓", icon: nil) {
                                Task { await markPurchased(item) }
                            }
                        } else {
                            HBSecondaryButton("Unmark as Purchased") {
                                Task { await markPurchased(item) }
                            }
                        }
                        Button("Edit Item") { showEdit = true }
                            .font(HBFont.bodyMedium)
                            .foregroundColor(HBColor.textSecondary)
                    }
                    .padding(.horizontal, HBSpacing.lg)
                    .padding(.bottom, HBSpacing.huge)
                }
            }
        }
    }

    @ViewBuilder
    private func priceCard(_ item: HouseItem) -> some View {
        HStack(spacing: HBSpacing.xxl) {
            VStack(alignment: .leading, spacing: HBSpacing.xs) {
                Text("Estimated")
                    .font(HBFont.labelLarge)
                    .foregroundColor(HBColor.textSecondary)
                HBMoneyText(item.estimatedPrice, size: .large)
            }
            if let actual = item.actualPrice {
                Divider().frame(height: 40)
                VStack(alignment: .leading, spacing: HBSpacing.xs) {
                    Text("Actual")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.textSecondary)
                    HBMoneyText(actual, size: .large, color: HBColor.success)
                }
                let diff = actual - item.estimatedPrice
                if diff != 0 {
                    Divider().frame(height: 40)
                    VStack(alignment: .leading, spacing: HBSpacing.xs) {
                        Text(diff > 0 ? "Over" : "Saved")
                            .font(HBFont.labelLarge)
                            .foregroundColor(HBColor.textSecondary)
                        HBMoneyText(abs(diff), size: .medium, color: diff > 0 ? HBColor.error : HBColor.success)
                    }
                }
            }
            Spacer()
        }
        .padding(HBSpacing.lg)
        .hbCardStyle()
    }

    @ViewBuilder
    private func detailSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: HBSpacing.md) {
            Text(title)
                .hbSectionHeader()
                .padding(.horizontal, HBSpacing.lg)
            VStack(alignment: .leading, spacing: HBSpacing.sm) {
                content()
            }
            .padding(HBSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(HBColor.surface)
            .cornerRadius(HBRadius.lg)
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
            .padding(.horizontal, HBSpacing.lg)
        }
    }

    // MARK: - Actions

    private func loadItem() async {
        item = try? await repos.items.fetch(byID: itemID)
    }

    private func markPurchased(_ item: HouseItem) async {
        item.isPurchased.toggle()
        item.purchasedAt = item.isPurchased ? Date() : nil
        item.status = item.isPurchased ? .completed : .planned
        item.updatedAt = Date()
        try? await repos.items.save(item)
        self.item = item
    }

    private func deleteItem() async {
        guard let item else { return }
        try? await repos.items.delete(item)
        dismiss()
    }
}

// MARK: - Detail Row

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(HBFont.bodySmall)
                .foregroundColor(HBColor.textSecondary)
            Spacer()
            Text(value)
                .font(HBFont.bodySmall)
                .foregroundColor(HBColor.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Flexible Wrap modifier

struct FlexibleWrap: ViewModifier {
    func body(content: Content) -> some View {
        content
    }
}

extension View {
    func flexibleWrap() -> some View {
        self.modifier(FlexibleWrap())
    }
}
