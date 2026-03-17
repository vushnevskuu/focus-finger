import SwiftUI
import Combine

enum SessionState: String {
    case idle
    case focusing
    case returning
    case completed
    case targetUnavailable
}

enum FingerStyle: String, CaseIterable, Identifiable {
    case glossy3D

    static var allCases: [FingerStyle] { [.glossy3D] }

    var id: String { rawValue }

    var label: String {
        switch self {
        case .glossy3D: return "Glossy 3D"
        }
    }
}

final class FocusSession: ObservableObject {
    @Published var state: SessionState = .idle

    // Target
    @Published var allowedSpaceIDs: Set<UInt64> = []
    @Published var targetAppBundleID: String?
    @Published var targetAppName: String?
    @Published var targetPID: pid_t?

    // Timer
    @Published var durationMinutes: Int {
        didSet { UserDefaults.standard.set(durationMinutes, forKey: "ff_duration") }
    }
    @Published var remainingSeconds: Int = 0
    @Published var customMinutes: String = ""

    // Settings
    @Published var volume: Double {
        didSet { UserDefaults.standard.set(volume, forKey: "ff_volume") }
    }
    @Published var fingerStyle: FingerStyle {
        didSet { UserDefaults.standard.set(fingerStyle.rawValue, forKey: "ff_fingerStyle") }
    }

    // Stats
    @Published var violationCount: Int = 0

    init() {
        let defaults = UserDefaults.standard
        self.durationMinutes = defaults.object(forKey: "ff_duration") as? Int ?? 25
        self.volume = 0.6
        if let raw = defaults.string(forKey: "ff_fingerStyle"),
           let style = FingerStyle(rawValue: raw) {
            self.fingerStyle = style
        } else {
            self.fingerStyle = .glossy3D
        }
    }

    var formattedRemaining: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    var isActive: Bool {
        state == .focusing || state == .returning
    }

    func reset() {
        state = .idle
        allowedSpaceIDs = []
        targetAppBundleID = nil
        targetAppName = nil
        targetPID = nil
        remainingSeconds = 0
        violationCount = 0
    }
}
