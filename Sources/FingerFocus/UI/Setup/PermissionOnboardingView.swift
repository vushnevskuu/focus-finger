import SwiftUI

struct PermissionOnboardingView: View {
    @EnvironmentObject var permissions: PermissionService
    @State private var appeared = false

    var body: some View {
        VStack(spacing: AppTheme.spacingLarge) {
            Spacer()

            VStack(spacing: 12) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 44, weight: .light))
                    .foregroundColor(AppTheme.accent)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : -10)

                Text("Permissions Required")
                    .font(AppTheme.titleFont)
                    .opacity(appeared ? 1 : 0)

                Text("FingerFocus needs a couple of system permissions to keep you on track.")
                    .font(AppTheme.bodyFont)
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 340)
                    .opacity(appeared ? 1 : 0)
            }

            VStack(spacing: 10) {
                PermissionRow(
                    title: "Accessibility",
                    description: "Monitor active windows and bring you back to focus",
                    iconName: "hand.raised",
                    isGranted: permissions.accessibilityGranted,
                    action: { permissions.requestAccessibility() }
                )
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 15)

            VStack(spacing: 12) {
                if !permissions.allGranted {
                    SecondaryButton("Check Again", icon: "arrow.clockwise") {
                        permissions.checkAll()
                    }

                    if permissions.checkAttempts >= 3 {
                        SecondaryButton("Skip (already granted in Settings)", icon: "arrow.right") {
                            permissions.skipPermissionCheck()
                        }

                        Text("Use if permission is enabled but not detected")
                            .font(AppTheme.captionFont)
                            .foregroundColor(AppTheme.textMuted)
                    } else {
                        Text("Grant Accessibility permission, then check again")
                            .font(AppTheme.captionFont)
                            .foregroundColor(AppTheme.textMuted)
                    }
                } else {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppTheme.success)
                        Text("All set — go back to start your session")
                            .font(AppTheme.captionFont)
                            .foregroundColor(AppTheme.success)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.3), value: permissions.allGranted)

            Spacer()
        }
        .padding(AppTheme.spacingLarge)
        .onAppear {
            permissions.startPolling()
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                appeared = true
            }
        }
        .onDisappear {
            permissions.stopPolling()
        }
    }
}
