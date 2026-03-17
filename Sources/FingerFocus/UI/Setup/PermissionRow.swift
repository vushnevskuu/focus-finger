import SwiftUI

struct PermissionRow: View {
    let title: String
    let description: String
    let iconName: String
    let isGranted: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isGranted ? AppTheme.success.opacity(0.15) : AppTheme.accent.opacity(0.12))
                    .frame(width: 40, height: 40)

                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(isGranted ? AppTheme.success : AppTheme.accent)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))

                    if isGranted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.success)
                    }
                }

                Text(description)
                    .font(AppTheme.captionFont)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            if !isGranted {
                SecondaryButton("Grant", icon: "arrow.right") {
                    action()
                }
            } else {
                Text("Granted")
                    .font(AppTheme.captionFont)
                    .foregroundColor(AppTheme.success)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule().fill(AppTheme.success.opacity(0.12))
                    )
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .fill(.ultraThinMaterial)
        )
    }
}
