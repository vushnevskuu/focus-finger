import SwiftUI

struct CompletionView: View {
    let violationCount: Int
    let onDismiss: () -> Void

    @State private var appeared = false
    @State private var glowPulse = false

    var body: some View {
        VStack(spacing: AppTheme.spacingLarge) {
            Spacer()

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppTheme.success.opacity(glowPulse ? 0.15 : 0.05))
                        .frame(width: 100, height: 100)
                        .blur(radius: 20)
                        .animation(
                            .easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                            value: glowPulse
                        )

                    Text("✅")
                        .font(.system(size: 56))
                        .scaleEffect(appeared ? 1.0 : 0.3)
                }

                Text("Session Complete")
                    .font(.system(size: 26, weight: .bold))

                Text("Nice. You stayed in focus.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(AppTheme.textSecondary)

                if violationCount > 0 {
                    HStack(spacing: 6) {
                        Text("☝️")
                            .font(.system(size: 14))
                        Text("\(violationCount) distraction\(violationCount == 1 ? "" : "s") caught and handled")
                            .font(AppTheme.captionFont)
                            .foregroundColor(AppTheme.textMuted)
                    }
                    .padding(.top, 4)
                } else {
                    Text("Zero distractions — perfect session!")
                        .font(AppTheme.captionFont)
                        .foregroundColor(AppTheme.success)
                        .padding(.top, 4)
                }
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            Spacer()

            PrimaryButton("Done", icon: "checkmark") {
                onDismiss()
            }
            .padding(.horizontal, 40)
            .opacity(appeared ? 1 : 0)

            Spacer()
        }
        .padding(AppTheme.spacingLarge)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                glowPulse = true
            }
        }
    }
}
