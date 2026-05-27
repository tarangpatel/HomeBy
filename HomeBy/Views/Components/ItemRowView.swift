// ItemRowView.swift
// HomeBy — reusable row used in list and dashboard.

import SwiftUI

struct ItemRowView: View {
    let item: HouseItem

    var body: some View {
        HStack(spacing: HBSpacing.md) {
            // Thumbnail or category icon
            itemThumbnail
                .frame(width: 52, height: 52)
                .cornerRadius(HBRadius.sm)

            VStack(alignment: .leading, spacing: HBSpacing.xs) {
                Text(item.name)
                    .font(HBFont.headlineSmall)
                    .foregroundColor(item.isPurchased ? HBColor.textTertiary : HBColor.textPrimary)
                    .strikethrough(item.isPurchased)
                    .lineLimit(1)

                HStack(spacing: HBSpacing.sm) {
                    HBPriorityPill(priority: item.priority)
                    HBSeasonBadge(season: item.season)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: HBSpacing.xs) {
                HBMoneyText(item.estimatedPrice, size: .small, color: item.isPurchased ? HBColor.textTertiary : HBColor.primary)
                if item.isPurchased {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(HBColor.success)
                        .font(.system(size: 16))
                } else {
                    Text(item.category.rawValue)
                        .font(HBFont.labelSmall)
                        .foregroundColor(HBColor.textTertiary)
                }
            }
        }
        .padding(HBSpacing.md)
        .hbCardStyle()
    }

    @ViewBuilder
    private var itemThumbnail: some View {
        if let data = item.imageData, let uiImg = UIImage(data: data) {
            Image(uiImage: uiImg)
                .resizable()
                .scaledToFill()
                .clipped()
        } else {
            ZStack {
                Rectangle()
                    .fill(HBColor.categoryColor(item.category).opacity(0.12))
                Image(systemName: item.category.icon)
                    .font(.system(size: 22))
                    .foregroundColor(HBColor.categoryColor(item.category))
            }
        }
    }
}
