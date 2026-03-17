import AppKit
import Combine

final class FocusEnforcer: ObservableObject {
    @Published var session: FocusSession

    private let monitor = ActiveAppMonitor()
    private let soundPlayer = SoundPlayer()
    private let timerService = TimerService()
    private let overlayController = PunishmentOverlayController()
    private let hudController = SessionHUDController()

    private var lastViolationTime: Date?
    private let violationCooldown: TimeInterval = 1.5

    /// The last app that was active on an allowed Space — used to snap back
    private var lastAllowedApp: NSRunningApplication?
    private var lastAllowedSpaceID: UInt64?

    private var returnRetryTimer: DispatchWorkItem?
    private var spacePollingTimer: Timer?

    private var ownBundleID: String? {
        Bundle.main.bundleIdentifier
    }

    init(session: FocusSession) {
        self.session = session
    }

    // MARK: - Session Lifecycle

    func startSession() {
        guard !session.allowedSpaceIDs.isEmpty else { return }

        // Capture current frontmost app as the return target
        if let frontApp = ActiveAppMonitor.frontmostApp,
           frontApp.bundleIdentifier != ownBundleID {
            session.targetAppBundleID = frontApp.bundleIdentifier
            session.targetAppName = frontApp.localizedName
            session.targetPID = frontApp.processIdentifier
            lastAllowedApp = frontApp
        }

        // If FingerFocus is frontmost, find a regular user app behind us
        if lastAllowedApp == nil {
            let skipBundles: Set<String> = [
                ownBundleID ?? "", "com.apple.systempreferences",
                "com.apple.finder", "com.apple.loginwindow"
            ]
            let ownPID = ProcessInfo.processInfo.processIdentifier
            let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
            if let wl = CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]] {
                for w in wl {
                    guard let pid = w[kCGWindowOwnerPID as String] as? pid_t,
                          pid != ownPID,
                          let layer = w[kCGWindowLayer as String] as? Int,
                          layer == 0 else { continue }
                    if let app = NSRunningApplication(processIdentifier: pid),
                       app.activationPolicy == .regular,
                       let bid = app.bundleIdentifier,
                       !skipBundles.contains(bid) {
                        lastAllowedApp = app
                        session.targetAppBundleID = bid
                        session.targetAppName = app.localizedName
                        session.targetPID = app.processIdentifier
                        break
                    }
                }
            }
        }

        // #region agent log
        dbg("startSession", [
            "allowedSpaces": session.allowedSpaceIDs.map { $0 },
            "activeSpace": SpaceManager.shared.activeSpaceID,
            "lastAllowedSpace": SpaceManager.shared.activeSpaceID,
            "targetApp": session.targetAppBundleID ?? "nil",
            "targetPID": session.targetPID ?? 0,
            "lastAllowedApp": lastAllowedApp?.bundleIdentifier ?? "nil",
            "ownBundle": ownBundleID ?? "nil"
        ], hyp: "C,E")
        // #endregion

        session.state = .focusing
        session.violationCount = 0
        session.remainingSeconds = session.durationMinutes * 60
        lastAllowedSpaceID = SpaceManager.shared.activeSpaceID
        // #region agent log
        dbg("stateSetToFocusing", ["state": "focusing"], hyp: "H1")
        // #endregion

        soundPlayer.setVolume(session.volume)

        timerService.onTick = { [weak self] remaining in
            guard let self else { return }
            self.session.remainingSeconds = remaining
            self.hudController.update(session: self.session)
        }
        timerService.onComplete = { [weak self] in
            self?.completeSession()
        }
        timerService.start(durationMinutes: session.durationMinutes)

        monitor.onSpaceChanged = { [weak self] in
            self?.handleSpaceChange()
        }
        monitor.onAppChanged = { [weak self] app in
            self?.trackFrontApp(app)
        }
        monitor.start()

        hudController.show(
            on: NSScreen.main,
            spaceID: SpaceManager.shared.activeSpaceID,
            session: session
        ) { [weak self] in
            // #region agent log
            dbg("hud-stop-requested", ["source": "hold"], hyp: "HUD")
            // #endregion
            self?.stopSession()
        }
        startSpacePolling()
        setMainWindowHidden(true)
    }

    func stopSession() {
        stopSpacePolling()
        monitor.stop()
        timerService.stop()
        overlayController.dismiss(animated: false)
        hudController.dismiss()
        session.reset()
        lastAllowedApp = nil
        lastAllowedSpaceID = nil
        setMainWindowHidden(false)
    }

    private func completeSession() {
        stopSpacePolling()
        monitor.stop()
        timerService.stop()
        overlayController.dismiss(animated: false)
        hudController.dismiss()

        session.state = .completed
        soundPlayer.playCompletion()
        lastAllowedApp = nil
        lastAllowedSpaceID = nil
        setMainWindowHidden(false)
    }

    // MARK: - App Tracking

    private func trackFrontApp(_ app: NSRunningApplication) {
        guard session.isActive else { return }
        if app.bundleIdentifier == ownBundleID { return }

        let currentSpace = SpaceManager.shared.activeSpaceID
        let isAllowed = session.allowedSpaceIDs.contains(currentSpace)
        // #region agent log
        dbg("trackFrontApp", [
            "app": app.bundleIdentifier ?? "?",
            "currentSpace": currentSpace,
            "isAllowed": isAllowed,
            "willUpdate": isAllowed,
            "willEnforce": !isAllowed
        ], hyp: "B,E")
        // #endregion
        if isAllowed {
            lastAllowedApp = app
            lastAllowedSpaceID = currentSpace
        } else {
            handleSpaceChange()
        }
    }

    // MARK: - Space Violation

    private func handleSpaceChange() {
        guard session.isActive else { return }

        let currentSpace = SpaceManager.shared.activeSpaceID
        let isAllowed = session.allowedSpaceIDs.contains(currentSpace)
        // #region agent log
        dbg("handleSpaceChange", [
            "currentSpace": currentSpace,
            "allowedSpaces": session.allowedSpaceIDs.map { $0 },
            "isAllowed": isAllowed,
            "overlayVisible": overlayController.isVisible,
            "lastAllowedSpace": lastAllowedSpaceID ?? 0
        ], hyp: "C,D")
        // #endregion

        if isAllowed {
            lastAllowedSpaceID = currentSpace
            session.state = .focusing
            hudController.show(
                on: NSScreen.main,
                spaceID: currentSpace,
                session: session
            ) { [weak self] in
                // #region agent log
                dbg("hud-stop-requested", ["source": "hold"], hyp: "HUD")
                // #endregion
                self?.stopSession()
            }
            hudController.update(session: session)
            return
        }

        // ALWAYS return immediately — no delays
        forceReturn()

        // Cooldown: skip overlay + sound for rapid re-violations
        if let last = lastViolationTime,
           Date().timeIntervalSince(last) < violationCooldown {
            return
        }

        triggerViolation()
    }

    private func triggerViolation() {
        // #region agent log
        dbg("triggerViolation", ["violationCount": session.violationCount + 1], hyp: "A,D")
        // #endregion
        lastViolationTime = Date()
        session.violationCount += 1
        session.state = .returning
        hudController.update(session: session)

        soundPlayer.playViolation()

        // #region agent log
        dbg("overlayShowStart", ["violationCount": session.violationCount], hyp: "H2")
        // #endregion
        overlayController.show(
            fingerStyle: session.fingerStyle,
            on: NSScreen.main
        ) { [weak self] in
            self?.session.state = .focusing
            self?.hudController.update(session: self!.session)
        }
    }

    /// Immediately switch back to an allowed Space + schedule retries
    private func forceReturn() {
        returnRetryTimer?.cancel()

        guard let targetSpace = lastAllowedSpaceID ?? session.allowedSpaceIDs.first else {
            session.state = .targetUnavailable
            hudController.update(session: session)
            return
        }

        // #region agent log
        dbg("forceReturn", [
            "targetSpace": targetSpace,
            "currentSpace": SpaceManager.shared.activeSpaceID,
            "lastAllowedApp": lastAllowedApp?.bundleIdentifier ?? "nil",
            "lastAllowedSpace": lastAllowedSpaceID ?? 0
        ], hyp: "E")
        // #endregion

        doSpaceSwitch(targetSpace)

        // Retry after 300ms if still on wrong space
        let retry = DispatchWorkItem { [weak self] in
            guard let self, self.session.isActive else { return }
            let cur = SpaceManager.shared.activeSpaceID
            if !self.session.allowedSpaceIDs.contains(cur) {
                // #region agent log
                dbg("forceReturn-retry", ["currentSpace": cur, "targetSpace": targetSpace], hyp: "E")
                // #endregion
                self.doSpaceSwitch(targetSpace)

                // Second retry after another 300ms
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                    guard let self, self.session.isActive else { return }
                    let cur2 = SpaceManager.shared.activeSpaceID
                    if !self.session.allowedSpaceIDs.contains(cur2) {
                        // #region agent log
                        dbg("forceReturn-retry2", ["currentSpace": cur2, "targetSpace": targetSpace], hyp: "E")
                        // #endregion
                        self.doSpaceSwitch(targetSpace)
                    }
                }
            }
        }
        returnRetryTimer = retry
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: retry)
    }

    private func doSpaceSwitch(_ targetSpace: UInt64) {
        let beforeSpace = SpaceManager.shared.activeSpaceID
        SpaceManager.shared.switchToSpace(targetSpace)
        let afterSpace = SpaceManager.shared.activeSpaceID
        // #region agent log
        dbg("doSpaceSwitch", [
            "targetSpace": targetSpace,
            "beforeSpace": beforeSpace,
            "afterSpace": afterSpace,
            "lastAllowedApp": lastAllowedApp?.bundleIdentifier ?? "nil"
        ], hyp: "E")
        // #endregion
        if let app = lastAllowedApp, !app.isTerminated {
            app.activate()
        }
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            // #region agent log
            dbg("doSpaceSwitch-final", [
                "targetSpace": targetSpace,
                "finalSpace": SpaceManager.shared.activeSpaceID,
                "isAllowed": self.session.allowedSpaceIDs.contains(SpaceManager.shared.activeSpaceID)
            ], hyp: "E")
            // #endregion
        }
    }

    private func setMainWindowHidden(_ hidden: Bool) {
        (NSApp.delegate as? AppDelegate)?.setSessionWindowHidden(hidden)
    }

    // MARK: - Space Polling (fallback for unreliable notifications)

    private var lastPolledSpace: UInt64 = 0

    private func startSpacePolling() {
        stopSpacePolling()
        lastPolledSpace = SpaceManager.shared.activeSpaceID
        spacePollingTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self, self.session.isActive else { return }
            let currentSpace = SpaceManager.shared.activeSpaceID
            if currentSpace != self.lastPolledSpace {
                let previousSpace = self.lastPolledSpace
                self.lastPolledSpace = currentSpace
                // #region agent log
                dbg("spacePoll-detected", ["currentSpace": currentSpace, "previousSpace": previousSpace, "isAllowed": self.session.allowedSpaceIDs.contains(currentSpace)], hyp: "POLL")
                // #endregion
                self.handleSpaceChange()
            }
        }
    }

    private func stopSpacePolling() {
        spacePollingTimer?.invalidate()
        spacePollingTimer = nil
    }

    func resumeIfPossible() {
        guard session.state == .targetUnavailable else { return }

        if let bundleID = session.targetAppBundleID,
           let app = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first,
           !app.isTerminated {
            lastAllowedApp = app
            session.targetPID = app.processIdentifier
            session.state = .focusing
            monitor.start()
            hudController.update(session: session)
        }
    }
}
