import SwiftUI
import SwiftData

struct WatchConfigurationView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    @State private var config: WatchConfiguration?
    @State private var isEnabled = false
    @State private var rotationInterval = 30
    @State private var selectedItemIDs: Set<UUID> = []
    @State private var syncStatus: SyncStatus = .idle
    @State private var showSelectedReview = false

    private let intervalOptions = [10, 20, 30, 40, 50, 60]

    enum SyncStatus: Equatable {
        case idle
        case syncing
        case success
        case failed(String)
    }

    var body: some View {
        List {
            displaySettingsSection
            itemSelectionSection
            selectedReviewSection
            syncSection
        }
        .navigationTitle("Watch Config")
        .onAppear(perform: loadConfiguration)
    }

    // MARK: - Display Settings

    private var displaySettingsSection: some View {
        Section {
            Toggle("Enable Watch Display", isOn: $isEnabled)

            Picker("Rotation Interval", selection: $rotationInterval) {
                ForEach(intervalOptions, id: \.self) { seconds in
                    Text("\(seconds) seconds").tag(seconds)
                }
            }
        } header: {
            Text("Display Settings")
        } footer: {
            Text("When disabled, the watch will show \"Display Disabled\".")
        }
    }

    // MARK: - Item Selection

    private var itemSelectionSection: some View {
        Section {
            if categories.isEmpty {
                Text("No categories created yet")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(categories) { category in
                    categorySelectionRow(category)
                }
            }
        } header: {
            HStack {
                Text("Select Items")
                Spacer()
                Text("\(selectedItemIDs.count) selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func categorySelectionRow(_ category: Category) -> some View {
        DisclosureGroup {
            let sorted = category.items.sorted { $0.sortOrder < $1.sortOrder }
            ForEach(sorted) { item in
                itemToggleRow(item)
            }
            if category.items.isEmpty {
                Text("No items in this category")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } label: {
            HStack {
                Text(category.name)
                    .font(.headline)
                Spacer()
                let selectedCount = category.items.filter { selectedItemIDs.contains($0.id) }.count
                Text("\(selectedCount)/\(category.items.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button {
                    selectAllInCategory(category)
                } label: {
                    Text(allSelectedInCategory(category) ? "Deselect All" : "Select All")
                        .font(.caption)
                }
                .buttonStyle(.borderless)
            }
        }
    }

    private func itemToggleRow(_ item: Item) -> some View {
        Button {
            toggleItem(item.id)
        } label: {
            HStack {
                Image(systemName: selectedItemIDs.contains(item.id) ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selectedItemIDs.contains(item.id) ? .blue : .secondary)
                Text(item.text)
                    .foregroundStyle(.primary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Selected Review

    private var selectedReviewSection: some View {
        Section {
            if selectedItemIDs.isEmpty {
                Text("No items selected")
                    .foregroundStyle(.secondary)
            } else {
                DisclosureGroup("Review Selected Items (\(selectedItemIDs.count))") {
                    ForEach(categorizedSelectedItems, id: \.category.id) { group in
                        ForEach(group.items) { item in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(item.text)
                                    Text(group.category.name)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    toggleItem(item.id)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                }
            }
        } header: {
            Text("Selected Items")
        }
    }

    private struct CategoryGroup: Identifiable {
        var id: UUID { category.id }
        let category: Category
        let items: [Item]
    }

    private var categorizedSelectedItems: [CategoryGroup] {
        categories.compactMap { category in
            let selected = category.sortedItems.filter { selectedItemIDs.contains($0.id) }
            guard !selected.isEmpty else { return nil }
            return CategoryGroup(category: category, items: selected)
        }
    }

    // MARK: - Sync Section

    private var syncSection: some View {
        Section {
            Button {
                syncToWatch()
            } label: {
                HStack {
                    Spacer()
                    switch syncStatus {
                    case .idle:
                        Label("Sync to Watch", systemImage: "arrow.triangle.2.circlepath")
                    case .syncing:
                        ProgressView()
                            .padding(.trailing, 8)
                        Text("Syncing...")
                    case .success:
                        Label("Synced!", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    case .failed(let message):
                        Label(message, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                    Spacer()
                }
            }
            .disabled(syncStatus == .syncing)

            if let lastSync = config?.lastSyncDate {
                Text("Last synced: \(lastSync.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Sync")
        } footer: {
            Text("Press sync to push your current configuration to Apple Watch.")
        }
    }

    // MARK: - Actions

    private func loadConfiguration() {
        let descriptor = FetchDescriptor<WatchConfiguration>()
        if let existing = try? modelContext.fetch(descriptor).first {
            config = existing
            isEnabled = existing.isEnabled
            rotationInterval = existing.rotationInterval
            selectedItemIDs = Set(existing.selectedItemIDs)
        } else {
            let newConfig = WatchConfiguration()
            modelContext.insert(newConfig)
            config = newConfig
        }
    }

    private func saveConfiguration() {
        guard let config else { return }
        config.isEnabled = isEnabled
        config.rotationInterval = rotationInterval
        config.selectedItemIDs = Array(selectedItemIDs)
    }

    private func toggleItem(_ id: UUID) {
        if selectedItemIDs.contains(id) {
            selectedItemIDs.remove(id)
        } else {
            selectedItemIDs.insert(id)
        }
    }

    private func selectAllInCategory(_ category: Category) {
        if allSelectedInCategory(category) {
            for item in category.items {
                selectedItemIDs.remove(item.id)
            }
        } else {
            for item in category.items {
                selectedItemIDs.insert(item.id)
            }
        }
    }

    private func allSelectedInCategory(_ category: Category) -> Bool {
        !category.items.isEmpty && category.items.allSatisfy { selectedItemIDs.contains($0.id) }
    }

    private func syncToWatch() {
        saveConfiguration()

        syncStatus = .syncing

        // Build sync payload
        var syncItems: [SyncPayload.SyncItem] = []
        for category in categories {
            for item in category.sortedItems where selectedItemIDs.contains(item.id) {
                syncItems.append(SyncPayload.SyncItem(
                    id: item.id,
                    text: item.text,
                    categoryName: category.name
                ))
            }
        }

        let payload = SyncPayload(
            isEnabled: isEnabled,
            rotationInterval: rotationInterval,
            items: syncItems
        )

        PhoneConnectivityManager.shared.sendConfiguration(payload) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    config?.lastSyncDate = Date()
                    syncStatus = .success
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        if syncStatus == .success {
                            syncStatus = .idle
                        }
                    }
                case .failure(let error):
                    syncStatus = .failed(error.localizedDescription)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                        if case .failed = syncStatus {
                            syncStatus = .idle
                        }
                    }
                }
            }
        }
    }
}
