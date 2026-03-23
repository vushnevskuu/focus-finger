import SwiftUI

struct CompletionView: View {
    let violationCount: Int
    let onDismiss: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: AppTheme.spacingLarge) {
            Spacer()

            VStack(spacing: 20) {
                Text("✓")
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.success)
                    .scaleEffect(appeared ? 1.0 : 0.3)

                Text("STAGE CLEAR")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.accent)
                    .tracking(2)

                Text("Nice. You stayed in focus.")
                    .font(.system(size: 14, weight: .regular, design: .monospaced))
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

            PrimaryButton("CONFIRM", icon: "checkmark") {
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
        }
    }
}
