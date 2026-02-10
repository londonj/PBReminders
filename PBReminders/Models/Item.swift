import Foundation
import SwiftData

@Model
final class Item {
    @Attribute(.unique) var id: UUID
    var text: String
    var createdDate: Date
    var sortOrder: Int

    var category: Category?

    init(text: String, sortOrder: Int = 0, category: Category? = nil) {
        self.id = UUID()
        self.text = text
        self.createdDate = Date()
        self.sortOrder = sortOrder
        self.category = category
    }
}
