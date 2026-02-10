import Foundation

/// Data transferred from iPhone to Watch via Watch Connectivity
struct SyncPayload: Codable {
    var isEnabled: Bool
    var rotationInterval: Int
    var items: [SyncItem]

    struct SyncItem: Codable, Identifiable, Equatable {
        var id: UUID
        var text: String
        var categoryName: String
    }

    func toDictionary() -> [String: Any] {
        guard let data = try? JSONEncoder().encode(self),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return [:]
        }
        return dict
    }

    static func fromDictionary(_ dict: [String: Any]) -> SyncPayload? {
        guard let data = try? JSONSerialization.data(withJSONObject: dict),
              let payload = try? JSONDecoder().decode(SyncPayload.self, from: data) else {
            return nil
        }
        return payload
    }
}
