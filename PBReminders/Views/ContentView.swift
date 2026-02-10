import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                CategoryListView()
            }
            .tabItem {
                Label("Reminders", systemImage: "list.bullet")
            }

            NavigationStack {
                WatchConfigurationView()
            }
            .tabItem {
                Label("Watch", systemImage: "applewatch")
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Category.self, Item.self, WatchConfiguration.self], inMemory: true)
}
