import Foundation
import SwiftData

@Model
final class WatchConfiguration {
    @Attribute(.unique) var id: UUID
    var isEnabled: Bool
    var rotationInterval: Int
    var selectedItemIDs: [UUID]
    var lastSyncDate: Date?

    init() {
        self.id = UUID()
        self.isEnabled = false
        self.rotationInterval = 30
        self.selectedItemIDs = []
        self.lastSyncDate = nil
    }
}
