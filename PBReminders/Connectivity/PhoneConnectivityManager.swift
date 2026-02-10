import Foundation
import WatchConnectivity

class PhoneConnectivityManager: NSObject, ObservableObject {
    static let shared = PhoneConnectivityManager()

    @Published var activationState: WCSessionActivationState = .notActivated
    @Published var isPaired: Bool = false
    @Published var isWatchAppInstalled: Bool = false

    private var session: WCSession?

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
            session?.activate()
        }
    }

    func sendConfiguration(_ payload: SyncPayload, completion: @escaping (Result<Void, SyncError>) -> Void) {
        guard let session else {
            completion(.failure(.watchConnectivityNotSupported))
            return
        }

        guard session.activationState == .activated else {
            completion(.failure(.sessionNotActivated))
            return
        }

        guard session.isPaired else {
            completion(.failure(.watchNotPaired))
            return
        }

        guard session.isWatchAppInstalled else {
            completion(.failure(.watchAppNotInstalled))
            return
        }

        do {
            let data = try JSONEncoder().encode(payload)
            let message: [String: Any] = ["syncPayload": data]

            // Use transferUserInfo for reliable delivery even if watch app isn't running
            session.transferUserInfo(message)
            // Also try sendMessage for immediate delivery if reachable
            if session.isReachable {
                session.sendMessage(message, replyHandler: { _ in
                    completion(.success(()))
                }, errorHandler: { _ in
                    // transferUserInfo was already queued, so consider it success
                    completion(.success(()))
                })
            } else {
                // transferUserInfo will deliver when possible
                completion(.success(()))
            }
        } catch {
            completion(.failure(.encodingFailed))
        }
    }

    enum SyncError: LocalizedError {
        case watchConnectivityNotSupported
        case sessionNotActivated
        case watchNotPaired
        case watchAppNotInstalled
        case encodingFailed

        var errorDescription: String? {
            switch self {
            case .watchConnectivityNotSupported:
                return "Watch Connectivity is not supported on this device."
            case .sessionNotActivated:
                return "Watch session is still connecting. Please try again."
            case .watchNotPaired:
                return "No Apple Watch is paired to this iPhone."
            case .watchAppNotInstalled:
                return "PBReminders is not installed on your Apple Watch. Install it from the Watch app."
            case .encodingFailed:
                return "Failed to prepare data for sync."
            }
        }
    }
}

extension PhoneConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.activationState = activationState
            self.isPaired = session.isPaired
            self.isWatchAppInstalled = session.isWatchAppInstalled
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        // Required for iOS
    }

    func sessionDidDeactivate(_ session: WCSession) {
        // Required for iOS - reactivate
        session.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isPaired = session.isPaired
            self.isWatchAppInstalled = session.isWatchAppInstalled
        }
    }
}
