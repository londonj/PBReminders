import SwiftUI

@main
struct PBRemindersWatchApp: App {
    @StateObject private var connectivityManager = WatchConnectivityManager.shared

    var body: some Scene {
        WindowGroup {
            ReminderDisplayView()
                .environmentObject(connectivityManager)
        }
    }
}
