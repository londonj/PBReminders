import Foundation
import Combine

class ReminderDisplayViewModel: ObservableObject {
    @Published var currentIndex: Int = 0
    @Published var isPaused: Bool = false
    @Published var secondsRemaining: Int = 0

    private var items: [SyncPayload.SyncItem] = []
    private var rotationInterval: Int = 30
    private var timer: Timer?

    var totalItems: Int { items.count }

    var currentItem: SyncPayload.SyncItem? {
        guard !items.isEmpty, currentIndex < items.count else { return nil }
        return items[currentIndex]
    }

    func updateItems(_ newItems: [SyncPayload.SyncItem], interval: Int) {
        items = newItems
        rotationInterval = interval
        currentIndex = 0
        secondsRemaining = interval
        if !items.isEmpty && !isPaused {
            startTimer()
        }
    }

    func updateInterval(_ interval: Int) {
        rotationInterval = interval
        secondsRemaining = interval
        if !isPaused {
            startTimer()
        }
    }

    func next() {
        guard !items.isEmpty else { return }
        currentIndex = (currentIndex + 1) % items.count
        resetTimer()
    }

    func previous() {
        guard !items.isEmpty else { return }
        currentIndex = (currentIndex - 1 + items.count) % items.count
        resetTimer()
    }

    func togglePause() {
        isPaused.toggle()
        if isPaused {
            stopTimer()
        } else {
            startTimer()
        }
    }

    func stop() {
        stopTimer()
        currentIndex = 0
    }

    private func startTimer() {
        stopTimer()
        secondsRemaining = rotationInterval
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            DispatchQueue.main.async {
                self.secondsRemaining -= 1
                if self.secondsRemaining <= 0 {
                    self.advanceToNext()
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func resetTimer() {
        if !isPaused {
            startTimer()
        }
    }

    private func advanceToNext() {
        guard !items.isEmpty else { return }
        currentIndex = (currentIndex + 1) % items.count
        secondsRemaining = rotationInterval
    }
}
