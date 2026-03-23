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
        .defaultSize(width: 320, height: 380)
    }
}

struct ContentView: View {
    @EnvironmentObject var session: FocusSession
    @EnvironmentObject var permissions: PermissionService
    @StateObject private var enforcer: FocusEnforcerWrapper = FocusEnforcerWrapper()

    var body: some View {
        Group {
            if session.state == .idle {
                idleContent
            } else if session.isActive {
                sessionContent
            } else if session.state == .completed {
                completionContent
            }
        }
        .frame(width: contentWidth, height: contentHeight, alignment: .topLeading)
        .background(AppTheme.backgroundDark)
        .animation(.none, value: session.state)
        .preferredColorScheme(.dark)
    }

    private var contentWidth: CGFloat {
        switch session.state {
        case .idle: return 320
        case .completed: return 360
        default: return 320
        }
    }

    private var contentHeight: CGFloat {
        switch session.state {
        case .idle: return 380
        case .completed: return 360
        default: return 300
        }
    }

    private var idleContent: some View {
        SetupView {
            enforcer.instance(for: session).startSession()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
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
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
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
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(AppTheme.textMuted)
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var statusText: String {
        switch session.state {
        case .focusing: return "FULL FOCUS"
        case .returning: return "RETURNING..."
        case .targetUnavailable: return "UNAVAILABLE"
        default: return ""
        }
    }

    private var statusColor: Color {
        switch session.state {
        case .focusing: return AppTheme.success
        case .returning: return AppTheme.destructive
        case .targetUnavailable: return AppTheme.warning
        default: return .secondary
        }
    }
}
