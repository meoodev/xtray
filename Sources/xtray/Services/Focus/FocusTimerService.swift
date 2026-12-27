import AppKit
import Foundation

@MainActor
final class FocusTimerService: ObservableObject {
    @Published private(set) var totalSeconds: Int = 25 * 60
    @Published private(set) var remainingSeconds: Int = 25 * 60
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var didFinish: Bool = false

    static let presetMinutes = [5, 15, 25, 45]

    private var timer: Timer?

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(totalSeconds))
    }

    var formattedRemaining: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    func selectPreset(minutes: Int) {
        stop()
        didFinish = false
        totalSeconds = max(1, minutes) * 60
        remainingSeconds = totalSeconds
    }

    func toggle() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func start() {
        guard !isRunning else { return }
        if remainingSeconds <= 0 {
            remainingSeconds = totalSeconds
        }
        didFinish = false
        isRunning = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
    }

    func pause() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    func reset() {
        stop()
        didFinish = false
        remainingSeconds = totalSeconds
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    private func tick() {
        guard remainingSeconds > 0 else {
            complete()
            return
        }
        remainingSeconds -= 1
        if remainingSeconds == 0 {
            complete()
        }
    }

    private func complete() {
        stop()
        didFinish = true
        NSSound(named: NSSound.Name("Glass"))?.play()
    }
}
