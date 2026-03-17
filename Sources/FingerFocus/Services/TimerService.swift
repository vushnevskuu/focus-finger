import Foundation
import Combine

final class TimerService: ObservableObject {
    @Published var remainingSeconds: Int = 0
    @Published var isFinished: Bool = false

    var onTick: ((Int) -> Void)?
    var onComplete: (() -> Void)?

    private var timerCancellable: AnyCancellable?

    func start(durationMinutes: Int) {
        remainingSeconds = durationMinutes * 60
        isFinished = false

        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if self.remainingSeconds > 0 {
                    self.remainingSeconds -= 1
                    self.onTick?(self.remainingSeconds)
                }
                if self.remainingSeconds <= 0 {
                    self.isFinished = true
                    self.stop()
                    self.onComplete?()
                }
            }
    }

    func stop() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    var formattedRemaining: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    deinit {
        stop()
    }
}
