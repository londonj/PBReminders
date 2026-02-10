import SwiftUI

struct ReminderDisplayView: View {
    @EnvironmentObject var connectivity: WatchConnectivityManager
    @StateObject private var viewModel = ReminderDisplayViewModel()

    var body: some View {
        Group {
            if !connectivity.isEnabled {
                disabledView
            } else if connectivity.items.isEmpty {
                noItemsView
            } else {
                activeReminderView
            }
        }
        .onChange(of: connectivity.items) {
            viewModel.updateItems(connectivity.items, interval: connectivity.rotationInterval)
        }
        .onChange(of: connectivity.isEnabled) {
            if connectivity.isEnabled {
                viewModel.updateItems(connectivity.items, interval: connectivity.rotationInterval)
            } else {
                viewModel.stop()
            }
        }
        .onChange(of: connectivity.rotationInterval) {
            viewModel.updateInterval(connectivity.rotationInterval)
        }
        .onAppear {
            if connectivity.isEnabled {
                viewModel.updateItems(connectivity.items, interval: connectivity.rotationInterval)
            }
        }
    }

    // MARK: - Disabled State

    private var disabledView: some View {
        VStack(spacing: 12) {
            Image(systemName: "applewatch.slash")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("Display Disabled")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - No Items State

    private var noItemsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("No reminders configured")
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Active Reminder

    private var activeReminderView: some View {
        VStack(spacing: 0) {
            // Category name
            if let current = viewModel.currentItem {
                Text(current.categoryName)
                    .font(.caption2)
                    .foregroundStyle(.blue)
                    .textCase(.uppercase)
                    .padding(.top, 4)

                Spacer()

                // Reminder text
                Text(current.text)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 8)

                Spacer()

                // Progress and controls
                bottomBar
            }
        }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    if value.translation.width < -20 {
                        viewModel.next()
                    } else if value.translation.width > 20 {
                        viewModel.previous()
                    }
                }
        )
        .onTapGesture {
            viewModel.next()
        }
    }

    private var bottomBar: some View {
        HStack {
            // Item position indicator
            Text("\(viewModel.currentIndex + 1)/\(viewModel.totalItems)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            Spacer()

            // Pause/Resume button
            Button {
                viewModel.togglePause()
            } label: {
                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.body)
                    .foregroundStyle(viewModel.isPaused ? .green : .orange)
            }
            .buttonStyle(.plain)

            Spacer()

            // Timer countdown
            if !viewModel.isPaused {
                Text("\(viewModel.secondsRemaining)s")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            } else {
                Text("Paused")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
    }
}
