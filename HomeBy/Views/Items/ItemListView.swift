// ItemListView.swift
// HomeBy

import SwiftUI

struct ItemListView: View {
    @Environment(AppRouter.self) private var router
    @Environment(RepositoryContainer.self) private var repos
    @State private var vm: ItemListViewModel?
    @State private var showFilters = false

    var body: some View {
        NavigationStack(path: Bindable(router).navigationPath) {
            Group {
                if let vm {
                    listContent(vm)
                } else {
                    HBLoadingView()
                }
            }
            .navigationTitle("My Home List")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarItems }
            .background(HBColor.background.ignoresSafeArea())
            .navigationDestination(for: AppRoute.self) { route in
                destinationView(for: route)
            }
        }
        .task {
            let viewModel = ItemListViewModel(repos: repos)
            vm = viewModel
            await viewModel.loadItems()
        }
        .sheet(isPresented: Bindable(router).isShowingAddItem) {
            AddEditItemView()
                .environment(repos)
                .onDisappear { Task { await vm?.loadItems() } }
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: HBSpacing.md) {
                if let vm, vm.activeFiltersCount > 0 {
                    Button {
                        vm.clearFilters()
                    } label: {
                        Label("Clear", systemImage: "xmark.circle.fill")
                            .labelStyle(.iconOnly)
                            .foregroundColor(HBColor.error)
                    }
                }
                Button {
                    showFilters = true
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.system(size: 20))
                            .foregroundColor(HBColor.primary)
                        if let vm, vm.activeFiltersCount > 0 {
                            Circle()
                                .fill(HBColor.primary)
                                .frame(width: 8, height: 8)
                                .offset(x: 2, y: -2)
                        }
                    }
                }
                Button {
                    router.presentAddItem()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(HBColor.primary)
                }
            }
        }
    }

    @ViewBuilder
    private func listContent(_ vm: ItemListViewModel) -> some View {
        VStack(spacing: 0) {
            // Search bar
            HStack(spacing: HBSpacing.sm) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(HBColor.textTertiary)
                TextField("Search items…", text: Binding(get: { vm.searchQuery }, set: { vm.searchQuery = $0 }))
                    .font(HBFont.bodyMedium)
                if !vm.searchQuery.isEmpty {
                    Button { vm.searchQuery = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(HBColor.textTertiary)
                    }
                }
            }
            .padding(HBSpacing.md)
            .background(HBColor.cardBg)
            .cornerRadius(HBRadius.md)
            .padding(.horizontal, HBSpacing.lg)
            .padding(.vertical, HBSpacing.md)

            // Sort picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: HBSpacing.sm) {
                    ForEach(ItemListViewModel.SortOption.allCases) { opt in
                        Button {
                            vm.sortOption = opt
                        } label: {
                            Text(opt.rawValue)
                                .font(HBFont.labelLarge)
                                .foregroundColor(vm.sortOption == opt ? .white : HBColor.textSecondary)
                                .padding(.horizontal, HBSpacing.md)
                                .padding(.vertical, HBSpacing.sm)
                                .background(vm.sortOption == opt ? HBColor.primary : HBColor.cardBg)
                                .cornerRadius(HBRadius.full)
                        }
                    }
                    Toggle("Done", isOn: Binding(
                        get: { vm.showCompletedItems },
                        set: { vm.showCompletedItems = $0 }
                    ))
                    .toggleStyle(.button)
                    .font(HBFont.labelLarge)
                    .padding(.horizontal, HBSpacing.md)
                    .padding(.vertical, HBSpacing.sm)
                    .background(vm.showCompletedItems ? HBColor.success : HBColor.cardBg)
                    .foregroundColor(vm.showCompletedItems ? .white : HBColor.textSecondary)
                    .cornerRadius(HBRadius.full)
                }
                .padding(.horizontal, HBSpacing.lg)
                .padding(.bottom, HBSpacing.md)
            }

            // Total bar
            if !vm.filteredItems.isEmpty {
                HStack {
                    Text("\(vm.filteredItems.count) item(s)")
                        .font(HBFont.labelLarge)
                        .foregroundColor(HBColor.textSecondary)
                    Spacer()
                    Text("Total: \(HBFormatter.formatCurrency(vm.totalFiltered))")
                        .font(HBFont.headlineSmall)
                        .foregroundColor(HBColor.primary)
                }
                .padding(.horizontal, HBSpacing.lg)
                .padding(.bottom, HBSpacing.sm)
            }

            if vm.filteredItems.isEmpty {
                if vm.items.isEmpty {
                    HBEmptyState(
                        icon: "house.badge.plus",
                        title: "Your List is Empty",
                        message: "Add appliances, services, repairs & seasonal tasks to get started.",
                        action: { router.presentAddItem() },
                        actionLabel: "Add First Item"
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    HBEmptyState(
                        icon: "magnifyingglass",
                        title: "No Results",
                        message: "Try adjusting your search or filters.",
                        action: { vm.clearFilters() },
                        actionLabel: "Clear Filters"
                    )
                    .frame(maxHeight: .infinity)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: HBSpacing.sm) {
                        ForEach(vm.filteredItems) { item in
                            Button {
                                router.push(.itemDetail(item.id))
                            } label: {
                                ItemRowView(item: item)
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, HBSpacing.lg)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    Task { await vm.deleteItem(item) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    router.push(.editItem(item.id))
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(HBColor.info)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    Task { await vm.togglePurchased(item) }
                                } label: {
                                    Label(
                                        item.isPurchased ? "Unmark" : "Done",
                                        systemImage: item.isPurchased ? "arrow.uturn.backward" : "checkmark"
                                    )
                                }
                                .tint(item.isPurchased ? HBColor.warning : HBColor.success)
                            }
                        }
                    }
                    .padding(.bottom, HBSpacing.huge)
                }
                .refreshable { await vm.loadItems() }
            }
        }
        .sheet(isPresented: $showFilters) {
            ItemFiltersSheet(vm: vm)
        }
    }

    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .itemDetail(let id):
            ItemDetailView(itemID: id)
                .environment(repos)
        case .editItem(let id):
            AddEditItemView(editingItemID: id)
                .environment(repos)
        default:
            EmptyView()
        }
    }
}

// MARK: - Filter Sheet

struct ItemFiltersSheet: View {
    @Bindable var vm: ItemListViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Category") {
                    categoryPicker
                }
                Section("Priority") {
                    priorityPicker
                }
                Section("Season") {
                    seasonPicker
                }
                Section("Status") {
                    statusPicker
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear All") {
                        vm.clearFilters()
                        dismiss()
                    }
                    .foregroundColor(HBColor.error)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    @ViewBuilder
    private var categoryPicker: some View {
        Picker("Category", selection: Binding(
            get: { vm.selectedCategory },
            set: { vm.selectedCategory = $0 }
        )) {
            Text("All Categories").tag(Optional<ItemCategory>.none)
            ForEach(ItemCategory.allCases) { cat in
                Label(cat.rawValue, systemImage: cat.icon).tag(Optional(cat))
            }
        }
        .pickerStyle(.menu)
    }

    @ViewBuilder
    private var priorityPicker: some View {
        Picker("Priority", selection: Binding(
            get: { vm.selectedPriority },
            set: { vm.selectedPriority = $0 }
        )) {
            Text("All Priorities").tag(Optional<Priority>.none)
            ForEach(Priority.allCases) { p in
                Text(p.rawValue).tag(Optional(p))
            }
        }
        .pickerStyle(.menu)
    }

    @ViewBuilder
    private var seasonPicker: some View {
        Picker("Season", selection: Binding(
            get: { vm.selectedSeason },
            set: { vm.selectedSeason = $0 }
        )) {
            Text("All Seasons").tag(Optional<Season>.none)
            ForEach(Season.allCases) { s in
                Text("\(s.icon) \(s.rawValue)").tag(Optional(s))
            }
        }
        .pickerStyle(.menu)
    }

    @ViewBuilder
    private var statusPicker: some View {
        Picker("Status", selection: Binding(
            get: { vm.selectedStatus },
            set: { vm.selectedStatus = $0 }
        )) {
            Text("All Statuses").tag(Optional<ItemStatus>.none)
            ForEach(ItemStatus.allCases) { s in
                Text(s.rawValue).tag(Optional(s))
            }
        }
        .pickerStyle(.menu)
    }
}

// ItemListViewModel already conforms to Observable via @Observable macro
