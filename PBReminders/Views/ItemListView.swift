import SwiftUI
import SwiftData

struct ItemListView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var category: Category

    @State private var showingAddSheet = false
    @State private var newItemText = ""
    @State private var editingItem: Item?
    @State private var editText = ""
    @State private var itemToDelete: Item?

    private var sortedItems: [Item] {
        category.items.sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        List {
            ForEach(sortedItems) { item in
                Text(item.text)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            itemToDelete = item
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }

                        Button {
                            editText = item.text
                            editingItem = item
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.orange)
                    }
            }
            .onMove(perform: moveItems)
        }
        .navigationTitle(category.name)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    newItemText = ""
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .overlay {
            if category.items.isEmpty {
                ContentUnavailableView(
                    "No Items",
                    systemImage: "text.badge.plus",
                    description: Text("Tap + to add a reminder")
                )
            }
        }
        .alert("New Reminder", isPresented: $showingAddSheet) {
            TextField("Reminder text", text: $newItemText)
            Button("Cancel", role: .cancel) { }
            Button("Add") {
                addItem()
            }
            .disabled(newItemText.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .alert("Edit Reminder", isPresented: Binding(
            get: { editingItem != nil },
            set: { if !$0 { editingItem = nil } }
        )) {
            TextField("Reminder text", text: $editText)
            Button("Cancel", role: .cancel) {
                editingItem = nil
            }
            Button("Save") {
                if let item = editingItem {
                    item.text = editText.trimmingCharacters(in: .whitespaces)
                }
                editingItem = nil
            }
            .disabled(editText.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .confirmationDialog(
            "Delete Reminder",
            isPresented: Binding(
                get: { itemToDelete != nil },
                set: { if !$0 { itemToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let item = itemToDelete {
                    modelContext.delete(item)
                }
                itemToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                itemToDelete = nil
            }
        } message: {
            Text("This will permanently delete this reminder.")
        }
    }

    private func addItem() {
        let trimmed = newItemText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let item = Item(text: trimmed, sortOrder: category.items.count, category: category)
        modelContext.insert(item)
    }

    private func moveItems(from source: IndexSet, to destination: Int) {
        var reordered = sortedItems
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, item) in reordered.enumerated() {
            item.sortOrder = index
        }
    }
}
