import SwiftUI
import AppKit

struct SessionHUDView: View {
    @ObservedObject var hudState: HUDState
    let onExitRequested: () -> Void

    @State private var holdStartDate: Date?
    @State private var holdProgress: Double = 0
    @State private var holdCompleted = false
    @State private var holdTimer: Timer?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.12), lineWidth: 4)

                    Circle()
                        .trim(from: 0, to: holdProgress)
                        .stroke(AppTheme.destructive, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .opacity(holdProgress > 0 ? 1 : 0)

                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                }
                .frame(width: 22, height: 22)

                VStack(alignment: .leading, spacing: 2) {
                    Text(hudState.remainingFormatted)
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(.primary)

                    Text(hudState.statusText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 8)

                if hudState.violationCount > 0 {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text("Violations")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(AppTheme.textMuted)
                        Text("\(hudState.violationCount)")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(AppTheme.destructive)
                    }
                }
            }

            Text(holdProgress > 0 ? "Keep holding for 3 seconds to stop" : "Hold for 3 seconds to stop")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(holdProgress > 0 ? AppTheme.destructive : AppTheme.textMuted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(width: 250)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.primary.opacity(0.06), lineWidth: 0.5)
        )
        .contentShape(RoundedRectangle(cornerRadius: 14))
        .onLongPressGesture(minimumDuration: 3, maximumDistance: 30, pressing: { pressing in
            if pressing {
                beginHoldIfNeeded()
            } else {
                cancelHoldIfNeeded()
            }
        }, perform: completeHold)
        .onDisappear {
            holdTimer?.invalidate()
            holdTimer = nil
        }
    }

    private var statusColor: Color {
        hudState.statusText == "Returning..." ? AppTheme.destructive : AppTheme.success
    }

    private func beginHoldIfNeeded() {
        guard holdStartDate == nil else { return }
        holdCompleted = false
        holdStartDate = Date()
        holdProgress = 0
        // #region agent log
        dbg("hud-hold-start", ["remaining": hudState.remainingFormatted, "violations": hudState.violationCount], hyp: "HUD")
        // #endregion

        holdTimer?.invalidate()
        holdTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            guard let start = holdStartDate else {
                timer.invalidate()
                return
            }
            let elapsed = Date().timeIntervalSince(start)
            holdProgress = min(elapsed / 3.0, 1.0)
        }
    }

    private func cancelHoldIfNeeded() {
        guard holdStartDate != nil else { return }
        holdTimer?.invalidate()
        holdTimer = nil

        if !holdCompleted {
            // #region agent log
            dbg("hud-hold-cancel", ["progress": holdProgress], hyp: "HUD")
            // #endregion
            holdProgress = 0
        }

        holdStartDate = nil
    }

    private func completeHold() {
        holdCompleted = true
        holdProgress = 1
        holdTimer?.invalidate()
        holdTimer = nil
        holdStartDate = nil
        // #region agent log
        dbg("hud-hold-complete", ["remaining": hudState.remainingFormatted, "violations": hudState.violationCount], hyp: "HUD")
        // #endregion
        onExitRequested()
    }
}

// MARK: - Observable HUD State

final class HUDState: ObservableObject {
    @Published var remainingFormatted: String = "00:00"
    @Published var statusText: String = "Full Focus"
    @Published var violationCount: Int = 0

    func update(from session: FocusSession) {
        remainingFormatted = session.formattedRemaining
        violationCount = session.violationCount
        switch session.state {
        case .focusing: statusText = "Full Focus"
        case .returning: statusText = "Returning..."
        case .targetUnavailable: statusText = "Target lost"
        default: statusText = "Focus"
        }
    }
}

// MARK: - HUD Window Controller

final class SessionHUDController {
    private var panel: NSPanel?
    private let hudState = HUDState()
    private var currentSpaceID: UInt64?

    func show(on screen: NSScreen?, spaceID: UInt64, session: FocusSession, onExitRequested: @escaping () -> Void) {
        if panel != nil, currentSpaceID == spaceID {
            update(session: session)
            return
        }
        dismiss()

        let targetScreen = screen ?? NSScreen.main ?? NSScreen.screens[0]
        let hudWidth: CGFloat = 250
        let hudHeight: CGFloat = 74
        let margin: CGFloat = 16

        let origin = CGPoint(
            x: targetScreen.frame.maxX - hudWidth - margin,
            y: targetScreen.frame.maxY - hudHeight - margin - 30
        )

        let panel = NSPanel(
            contentRect: CGRect(origin: origin, size: CGSize(width: hudWidth, height: hudHeight)),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.collectionBehavior = [.fullScreenAuxiliary, .stationary]
        panel.ignoresMouseEvents = false
        panel.isMovable = false

        hudState.update(from: session)
        let hostingView = NSHostingView(rootView: SessionHUDView(hudState: hudState, onExitRequested: onExitRequested))
        hostingView.frame = CGRect(origin: .zero, size: CGSize(width: hudWidth, height: hudHeight))
        hostingView.autoresizingMask = [.width, .height]
        panel.contentView = hostingView

        // #region agent log
        dbg("hud-show", ["spaceID": spaceID, "width": hudWidth, "height": hudHeight, "screenWidth": targetScreen.frame.width], hyp: "HUD")
        // #endregion
        panel.orderFrontRegardless()
        self.panel = panel
        self.currentSpaceID = spaceID
    }

    func update(session: FocusSession) {
        hudState.update(from: session)
    }

    func dismiss() {
        panel?.contentView = nil
        panel?.orderOut(nil)
        panel = nil
        currentSpaceID = nil
    }
}
