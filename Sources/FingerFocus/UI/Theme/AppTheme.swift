import SwiftUI

enum AppTheme {
    static let accent = Color(red: 0.39, green: 0.40, blue: 0.95) // soft indigo #6366F1
    static let accentSecondary = Color(red: 0.49, green: 0.50, blue: 0.96)

    static let backgroundDark = Color(red: 0.11, green: 0.11, blue: 0.12)   // #1C1C1E
    static let backgroundLight = Color(red: 0.96, green: 0.96, blue: 0.97)  // #F5F5F7
    static let surfaceDark = Color(red: 0.16, green: 0.16, blue: 0.18)
    static let surfaceLight = Color(red: 0.92, green: 0.92, blue: 0.94)

    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textMuted = Color.secondary.opacity(0.6)

    static let destructive = Color(red: 0.94, green: 0.33, blue: 0.31)
    static let success = Color(red: 0.30, green: 0.78, blue: 0.47)

    static let cornerRadius: CGFloat = 12
    static let cornerRadiusSmall: CGFloat = 8
    static let spacing: CGFloat = 16
    static let spacingSmall: CGFloat = 8
    static let spacingLarge: CGFloat = 24

    static let titleFont: Font = .system(size: 24, weight: .semibold, design: .default)
    static let headlineFont: Font = .system(size: 17, weight: .medium, design: .default)
    static let bodyFont: Font = .system(size: 14, weight: .regular, design: .default)
    static let captionFont: Font = .system(size: 12, weight: .regular, design: .default)
    static let monoFont: Font = .system(size: 32, weight: .medium, design: .monospaced)
}

struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    let padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .fill(colorScheme == .dark ? AppTheme.surfaceDark : AppTheme.surfaceLight)
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(Color.white.opacity(colorScheme == .dark ? 0.06 : 0.18), lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardModifier(padding: AppTheme.spacing))
    }

    func compactCardStyle() -> some View {
        modifier(CardModifier(padding: 12))
    }
}
