import SwiftUI

@main
struct FingerFocusApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var session = FocusSession()
    @StateObject private var permissions = PermissionService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
                .environmentObject(permissions)
        }
        .defaultSize(width: 480, height: 640)
    }
}

struct ContentView: View {
    @EnvironmentObject var session: FocusSession
    @EnvironmentObject var permissions: PermissionService
    @StateObject private var enforcer: FocusEnforcerWrapper = FocusEnforcerWrapper()

    var body: some View {
        ZStack {
            idleContent
                .opacity(session.state == .idle ? 1 : 0)
                .allowsHitTesting(session.state == .idle)

            sessionContent
                .opacity(session.isActive ? 1 : 0)
                .allowsHitTesting(session.isActive)

            completionContent
                .opacity(session.state == .completed ? 1 : 0)
                .allowsHitTesting(session.state == .completed)
        }
        .frame(width: 460, height: 540)
        .clipped()
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var idleContent: some View {
        if permissions.allGranted {
            SetupView {
                enforcer.instance(for: session).startSession()
            }
        } else {
            PermissionOnboardingView()
        }
    }

    private var sessionContent: some View {
        SessionActiveView(enforcer: enforcer.instance(for: session))
    }

    private var completionContent: some View {
        CompletionView(violationCount: session.violationCount) {
            session.reset()
        }
    }
}

/// Wrapper to lazily create FocusEnforcer with the correct session reference
final class FocusEnforcerWrapper: ObservableObject {
    private var enforcer: FocusEnforcer?
    private weak var boundSession: FocusSession?

    func instance(for session: FocusSession) -> FocusEnforcer {
        if let enforcer, boundSession === session {
            return enforcer
        }
        let e = FocusEnforcer(session: session)
        self.enforcer = e
        self.boundSession = session
        return e
    }
}

struct SessionActiveView: View {
    @EnvironmentObject var session: FocusSession
    let enforcer: FocusEnforcer

    @State private var dotPulse = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
                .opacity(dotPulse ? 0.4 : 1)
                .animation(
                    .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                    value: dotPulse
                )
                .onAppear { dotPulse = true }

            Text(session.formattedRemaining)
                .font(.system(size: 48, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
                .contentTransition(.numericText())

            Text(statusText)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(statusColor)

            if session.violationCount > 0 {
                HStack(spacing: 4) {
                    Text("☝️").font(.system(size: 14))
                    Text("\(session.violationCount)")
                        .font(.system(size: 16, weight: .semibold, design: .monospaced))
                        .foregroundColor(AppTheme.destructive)
                }
            }

            Spacer()

            Text("Hold the HUD for 3 seconds to exit")
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textMuted)
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var statusText: String {
        switch session.state {
        case .focusing: return "Full Focus"
        case .returning: return "Returning..."
        case .targetUnavailable: return "Target Unavailable"
        default: return ""
        }
    }

    private var statusColor: Color {
        switch session.state {
        case .focusing: return AppTheme.success
        case .returning: return AppTheme.destructive
        case .targetUnavailable: return .orange
        default: return .secondary
        }
    }
}
