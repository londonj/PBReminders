import Foundation
import SwiftData

@Model
final class Category {
    @Attribute(.unique) var id: UUID
    var name: String
    var createdDate: Date
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \Item.category)
    var items: [Item]

    init(name: String, sortOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.createdDate = Date()
        self.sortOrder = sortOrder
        self.items = []
    }

    var sortedItems: [Item] {
        items.sorted { $0.sortOrder < $1.sortOrder }
    }
}
