import AppKit
import Combine

final class PermissionService: ObservableObject {
    @Published var accessibilityGranted: Bool = false
    @Published var screenRecordingGranted: Bool = false
    @Published var manualOverride: Bool = false
    @Published var checkAttempts: Int = 0

    private var pollTimer: AnyCancellable?

    var allGranted: Bool {
        accessibilityGranted || manualOverride
    }

    init() {
        checkAll()
    }

    func checkAll() {
        checkAttempts += 1
        let axResult = AXIsProcessTrusted()
        let cgResult = CGPreflightScreenCaptureAccess()
        // #region agent log
        dbg("checkAll", [
            "AXIsProcessTrusted": axResult,
            "CGPreflightScreenCaptureAccess": cgResult,
            "bundleID": Bundle.main.bundleIdentifier ?? "nil",
            "attempt": checkAttempts
        ], hyp: "PERM")
        // #endregion
        accessibilityGranted = axResult
        screenRecordingGranted = cgResult
    }

    func skipPermissionCheck() {
        manualOverride = true
    }

    func requestAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
        startPolling()
    }

    func requestScreenRecording() {
        CGRequestScreenCaptureAccess()
        startPolling()
    }

    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
        startPolling()
    }

    func openScreenRecordingSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
        startPolling()
    }

    /// Poll for permission changes while user is in System Settings
    func startPolling() {
        pollTimer?.cancel()
        pollTimer = Timer.publish(every: 1.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkAll()
                if self?.allGranted == true {
                    self?.pollTimer?.cancel()
                }
            }
    }

    func stopPolling() {
        pollTimer?.cancel()
    }
}
