import SwiftUI
import SwiftData

struct CategoryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    @State private var showingAddSheet = false
    @State private var newCategoryName = ""
    @State private var editingCategory: Category?
    @State private var editName = ""
    @State private var categoryToDelete: Category?

    var body: some View {
        List {
            ForEach(categories) { category in
                NavigationLink(destination: ItemListView(category: category)) {
                    HStack {
                        Text(category.name)
                        Spacer()
                        Text("\(category.items.count) items")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        categoryToDelete = category
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        editName = category.name
                        editingCategory = category
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.orange)
                }
            }
            .onMove(perform: moveCategories)
        }
        .navigationTitle("Categories")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    newCategoryName = ""
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .overlay {
            if categories.isEmpty {
                ContentUnavailableView(
                    "No Categories",
                    systemImage: "folder.badge.plus",
                    description: Text("Tap + to create your first category")
                )
            }
        }
        .alert("New Category", isPresented: $showingAddSheet) {
            TextField("Category name", text: $newCategoryName)
            Button("Cancel", role: .cancel) { }
            Button("Add") {
                addCategory()
            }
            .disabled(newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .alert("Edit Category", isPresented: Binding(
            get: { editingCategory != nil },
            set: { if !$0 { editingCategory = nil } }
        )) {
            TextField("Category name", text: $editName)
            Button("Cancel", role: .cancel) {
                editingCategory = nil
            }
            Button("Save") {
                if let category = editingCategory {
                    category.name = editName.trimmingCharacters(in: .whitespaces)
                }
                editingCategory = nil
            }
            .disabled(editName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .confirmationDialog(
            "Delete Category",
            isPresented: Binding(
                get: { categoryToDelete != nil },
                set: { if !$0 { categoryToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete \"\(categoryToDelete?.name ?? "")\" and all its items", role: .destructive) {
                if let category = categoryToDelete {
                    modelContext.delete(category)
                }
                categoryToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                categoryToDelete = nil
            }
        } message: {
            Text("This will permanently delete the category and all items within it.")
        }
    }

    private func addCategory() {
        let trimmed = newCategoryName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let category = Category(name: trimmed, sortOrder: categories.count)
        modelContext.insert(category)
    }

    private func moveCategories(from source: IndexSet, to destination: Int) {
        var reordered = categories
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, category) in reordered.enumerated() {
            category.sortOrder = index
        }
    }
}
