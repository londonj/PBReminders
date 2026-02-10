import SwiftUI
import SwiftData

@main
struct PBRemindersApp: App {
    // Initialize early so WCSession is activated before user taps Sync
    private let connectivity = PhoneConnectivityManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Category.self, Item.self, WatchConfiguration.self])
    }
}
