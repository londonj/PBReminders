import Foundation
import WatchConnectivity

class WatchConnectivityManager: NSObject, ObservableObject {
    static let shared = WatchConnectivityManager()

    @Published var isEnabled: Bool = false
    @Published var rotationInterval: Int = 30
    @Published var items: [SyncPayload.SyncItem] = []

    private let storageKey = "watchConfig"

    override init() {
        super.init()
        loadFromStorage()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    private func processPayload(_ data: Data) {
        guard let payload = try? JSONDecoder().decode(SyncPayload.self, from: data) else { return }
        DispatchQueue.main.async {
            self.isEnabled = payload.isEnabled
            self.rotationInterval = payload.rotationInterval
            self.items = payload.items
            self.saveToStorage(data)
        }
    }

    private func saveToStorage(_ data: Data) {
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func loadFromStorage() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let payload = try? JSONDecoder().decode(SyncPayload.self, from: data) else { return }
        isEnabled = payload.isEnabled
        rotationInterval = payload.rotationInterval
        items = payload.items
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // Activation complete
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        if let data = message["syncPayload"] as? Data {
            processPayload(data)
        }
        replyHandler(["status": "received"])
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let data = message["syncPayload"] as? Data {
            processPayload(data)
        }
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        if let data = userInfo["syncPayload"] as? Data {
            processPayload(data)
        }
    }
}
