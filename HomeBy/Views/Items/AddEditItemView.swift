// AddEditItemView.swift
// HomeBy

import SwiftUI
import PhotosUI

struct AddEditItemView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos
    @Environment(\.dismiss) private var dismiss

    var editingItemID: UUID? = nil
    @State private var vm: AddEditItemViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm {
                    formContent(vm)
                } else {
                    HBLoadingView()
                }
            }
            .navigationTitle(vm?.title ?? "Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .background(HBColor.background.ignoresSafeArea())
        }
        .task {
            var editItem: HouseItem? = nil
            if let id = editingItemID {
                editItem = try? await repos.items.fetch(byID: id)
            }
            vm = AddEditItemViewModel(repos: repos, editingItem: editItem)
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
                .foregroundColor(HBColor.textSecondary)
        }
        ToolbarItem(placement: .confirmationAction) {
            if let vm {
                Button("Save") {
                    Task {
                        await vm.save()
                        if vm.isSaved { dismiss() }
                    }
                }
                .font(HBFont.headlineMedium)
                .foregroundColor(HBColor.primary)
                .disabled(!vm.isFormValid || vm.isLoading)
            }
        }
    }

    @ViewBuilder
    private func formContent(_ vm: AddEditItemViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: HBSpacing.lg) {
                // Validation errors
                if !vm.validationErrors.isEmpty {
                    VStack(alignment: .leading, spacing: HBSpacing.xs) {
                        ForEach(vm.validationErrors, id: \.self) { err in
                            Label(err, systemImage: "exclamationmark.circle.fill")
                                .font(HBFont.bodySmall)
                                .foregroundColor(HBColor.error)
                        }
                    }
                    .padding(HBSpacing.md)
                    .background(HBColor.error.opacity(0.08))
                    .cornerRadius(HBRadius.md)
                    .padding(.horizontal, HBSpacing.lg)
                }

                // Image picker
                imagePicker(vm)
                    .padding(.horizontal, HBSpacing.lg)

                // Essentials
                formSection("Essentials") {
                    HBFormField(label: "Item Name *") {
                        TextField("e.g. New Water Heater", text: Binding(get: { vm.name }, set: { vm.name = $0 }))
                            .hbFieldStyle()
                    }
                    HBFormField(label: "Description") {
                        TextField("Optional notes about the item…", text: Binding(get: { vm.itemDescription }, set: { vm.itemDescription = $0 }), axis: .vertical)
                            .lineLimit(3...5)
                            .hbFieldStyle()
                    }
                    HBFormField(label: "Estimated Price") {
                        HStack {
                            Text("$").foregroundColor(HBColor.textSecondary)
                            TextField("0", text: Binding(get: { vm.estimatedPriceText }, set: { vm.estimatedPriceText = $0 }))
                                .keyboardType(.numberPad)
                        }
                        .hbFieldStyle()
                    }
                    HBFormField(label: "Link (optional)") {
                        TextField("https://", text: Binding(get: { vm.purchaseURL }, set: { vm.purchaseURL = $0 }))
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                            .hbFieldStyle()
                    }
                }

                // Classification
                formSection("Classification") {
                    HBFormField(label: "Category") {
                        categoryPicker(vm)
                    }
                    HBFormField(label: "Priority") {
                        priorityPicker(vm)
                    }
                    HBFormField(label: "Best Season to Buy") {
                        seasonPicker(vm)
                    }
                    HBFormField(label: "Status") {
                        statusPicker(vm)
                    }
                }

                // Timing
                formSection("Timing") {
                    Toggle("Set Target Date", isOn: Binding(get: { vm.hasTargetDate }, set: { vm.hasTargetDate = $0 }))
                        .font(HBFont.bodyMedium)
                        .tint(HBColor.primary)
                        .padding(.horizontal, HBSpacing.lg)

                    if vm.hasTargetDate {
                        DatePicker(
                            "Target Date",
                            selection: Binding(get: { vm.targetDate }, set: { vm.targetDate = $0 }),
                            in: Date()...,
                            displayedComponents: .date
                        )
                        .padding(.horizontal, HBSpacing.lg)
                    }

                    Toggle("Enable Reminder", isOn: Binding(get: { vm.reminderEnabled }, set: { vm.reminderEnabled = $0 }))
                        .font(HBFont.bodyMedium)
                        .tint(HBColor.primary)
                        .padding(.horizontal, HBSpacing.lg)

                    if vm.reminderEnabled {
                        DatePicker(
                            "Remind me on",
                            selection: Binding(get: { vm.reminderDate }, set: { vm.reminderDate = $0 }),
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .padding(.horizontal, HBSpacing.lg)
                    }
                }

                // Notes
                formSection("Notes") {
                    TextField("Any extra notes…", text: Binding(get: { vm.notes }, set: { vm.notes = $0 }), axis: .vertical)
                        .lineLimit(3...8)
                        .hbFieldStyle()
                        .padding(.horizontal, HBSpacing.lg)
                }

                Spacer(minLength: HBSpacing.huge)
            }
            .padding(.top, HBSpacing.md)
        }
        .onChange(of: vm.selectedPhoto) { _, _ in
            Task { await vm.loadImage() }
        }
        .overlay(alignment: .bottom) {
            if vm.isLoading {
                HBLoadingView("Saving…")
                    .background(.ultraThinMaterial)
                    .cornerRadius(HBRadius.lg)
                    .padding()
            }
        }
    }

    @ViewBuilder
    private func imagePicker(_ vm: AddEditItemViewModel) -> some View {
        PhotosPicker(selection: Binding(get: { vm.selectedPhoto }, set: { vm.selectedPhoto = $0 }), matching: .images) {
            ZStack {
                if let data = vm.imageData, let uiImg = UIImage(data: data) {
                    Image(uiImage: uiImg)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .clipped()
                        .cornerRadius(HBRadius.lg)
                    // Edit overlay
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Label("Change Photo", systemImage: "pencil.circle.fill")
                                .font(HBFont.labelLarge)
                                .foregroundColor(.white)
                                .padding(HBSpacing.sm)
                                .background(Color.black.opacity(0.5))
                                .cornerRadius(HBRadius.sm)
                                .padding(HBSpacing.sm)
                        }
                    }
                    .frame(height: 180)
                } else {
                    VStack(spacing: HBSpacing.sm) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 36))
                            .foregroundColor(HBColor.primaryLight)
                        Text("Add Photo")
                            .font(HBFont.bodyMedium)
                            .foregroundColor(HBColor.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .background(HBColor.cardBg)
                    .cornerRadius(HBRadius.lg)
                    .overlay(
                        RoundedRectangle(cornerRadius: HBRadius.lg)
                            .stroke(HBColor.primaryLight, style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                    )
                }
            }
        }
    }

    @ViewBuilder
    private func formSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: HBSpacing.md) {
            Text(title)
                .hbSectionHeader()
                .padding(.horizontal, HBSpacing.lg)
            VStack(spacing: HBSpacing.md) {
                content()
            }
            .padding(.vertical, HBSpacing.md)
            .background(HBColor.surface)
            .cornerRadius(HBRadius.lg)
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
            .padding(.horizontal, HBSpacing.lg)
        }
    }

    @ViewBuilder
    private func categoryPicker(_ vm: AddEditItemViewModel) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: HBSpacing.sm) {
                ForEach(ItemCategory.allCases) { cat in
                    HBCategoryChip(
                        category: cat,
                        isSelected: vm.category == cat
                    ) { vm.category = cat }
                }
            }
            .padding(.horizontal, HBSpacing.lg)
            .padding(.vertical, HBSpacing.xs)
        }
    }

    @ViewBuilder
    private func priorityPicker(_ vm: AddEditItemViewModel) -> some View {
        HStack(spacing: HBSpacing.sm) {
            ForEach(Priority.allCases) { p in
                Button {
                    vm.priority = p
                } label: {
                    Text(p.rawValue)
                        .font(HBFont.labelLarge)
                        .foregroundColor(vm.priority == p ? .white : HBColor.priorityColor(p))
                        .padding(.horizontal, HBSpacing.md)
                        .padding(.vertical, HBSpacing.sm)
                        .background(vm.priority == p ? HBColor.priorityColor(p) : HBColor.priorityColor(p).opacity(0.12))
                        .cornerRadius(HBRadius.full)
                }
            }
        }
        .padding(.horizontal, HBSpacing.lg)
    }

    @ViewBuilder
    private func seasonPicker(_ vm: AddEditItemViewModel) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: HBSpacing.sm) {
                ForEach(Season.allCases) { s in
                    Button {
                        vm.season = s
                    } label: {
                        HStack(spacing: HBSpacing.xs) {
                            Text(s.icon)
                            Text(s.rawValue)
                                .font(HBFont.labelLarge)
                        }
                        .foregroundColor(vm.season == s ? .white : HBColor.textSecondary)
                        .padding(.horizontal, HBSpacing.md)
                        .padding(.vertical, HBSpacing.sm)
                        .background(vm.season == s ? HBColor.primary : HBColor.cardBg)
                        .cornerRadius(HBRadius.full)
                    }
                }
            }
            .padding(.horizontal, HBSpacing.lg)
        }
    }

    @ViewBuilder
    private func statusPicker(_ vm: AddEditItemViewModel) -> some View {
        Picker("Status", selection: Binding(get: { vm.status }, set: { vm.status = $0 })) {
            ForEach(ItemStatus.allCases) { s in
                Text(s.rawValue).tag(s)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, HBSpacing.lg)
    }
}

// MARK: - Form Field Wrapper

struct HBFormField<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: HBSpacing.xs) {
            Text(label)
                .font(HBFont.labelLarge)
                .foregroundColor(HBColor.textSecondary)
                .padding(.horizontal, HBSpacing.lg)
            content()
        }
    }
}

// MARK: - Field style modifier

extension View {
    func hbFieldStyle() -> some View {
        self
            .padding(HBSpacing.md)
            .background(HBColor.cardBg)
            .cornerRadius(HBRadius.md)
            .font(HBFont.bodyMedium)
    }
}

#Preview {
    AddEditItemView()
        .environment(AppRouter())
}
