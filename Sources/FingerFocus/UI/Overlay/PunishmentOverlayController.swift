import AppKit
import SwiftUI

final class PunishmentOverlayController {
    private var panel: NSPanel?
    private var dismissWorkItem: DispatchWorkItem?
    private var countdownTimer: Timer?
    private var overlayState: OverlayState?

    var onDismissed: (() -> Void)?

    var isVisible: Bool {
        panel?.isVisible ?? false
    }

    func show(
        fingerStyle: FingerStyle,
        on screen: NSScreen?,
        completion: @escaping () -> Void
    ) {
        dismiss(animated: false)

        let targetScreen = screen ?? NSScreen.main ?? NSScreen.screens[0]
        let screenFrame = targetScreen.frame

        let panel = NSPanel(
            contentRect: screenFrame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar + 1
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.ignoresMouseEvents = true
        panel.setFrame(screenFrame, display: false)

        let state = OverlayState(countdown: 1)
        self.overlayState = state

        let hostingView = NSHostingView(
            rootView: PunishmentOverlayView(state: state, fingerStyle: fingerStyle)
        )
        hostingView.frame = CGRect(origin: .zero, size: screenFrame.size)
        hostingView.autoresizingMask = [.width, .height]
        panel.contentView = hostingView
        panel.alphaValue = 1
        panel.orderFrontRegardless()
        self.panel = panel

        // Live countdown via ObservableObject — no view re-creation needed
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self, let state = self.overlayState else {
                timer.invalidate()
                return
            }
            if state.countdown > 0 {
                state.countdown -= 1
            } else {
                timer.invalidate()
            }
        }

        let workItem = DispatchWorkItem { [weak self] in
            self?.dismiss(animated: true)
            completion()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: workItem)
        dismissWorkItem = workItem
    }

    func dismiss(animated: Bool) {
        // #region agent log
        dbg("overlay-dismiss", ["animated": animated, "panelExists": panel != nil, "panelVisible": panel?.isVisible ?? false], hyp: "A")
        // #endregion
        countdownTimer?.invalidate()
        countdownTimer = nil
        dismissWorkItem?.cancel()
        dismissWorkItem = nil

        if animated {
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.3
                panel?.animator().alphaValue = 0
            }, completionHandler: { [weak self] in
                self?.panel?.contentView = nil
                self?.overlayState = nil
                self?.panel?.orderOut(nil)
                self?.panel = nil
                self?.onDismissed?()
            })
        } else {
            panel?.contentView = nil
            overlayState = nil
            panel?.orderOut(nil)
            panel = nil
        }
    }
}
