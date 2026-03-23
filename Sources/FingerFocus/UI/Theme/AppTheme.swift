import SwiftUI

enum AppTheme {
    // Tactical / sci-fi control console (Front Mission, XCOM)
    static let accent = Color(red: 0.91, green: 0.63, blue: 0.19)       // #E8A030 amber
    static let accentSecondary = Color(red: 0.95, green: 0.75, blue: 0.35)

    static let backgroundDark = Color(red: 0.04, green: 0.05, blue: 0.06)   // #0A0C10
    static let backgroundLight = Color(red: 0.96, green: 0.96, blue: 0.97)
    static let surfaceDark = Color(red: 0.08, green: 0.09, blue: 0.11)      // #141820 panel
    static let surfaceInset = Color(red: 0.055, green: 0.06, blue: 0.07)   // #0E1014 inset
    static let surfaceLight = Color(red: 0.92, green: 0.92, blue: 0.94)

    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textMuted = Color(red: 0.42, green: 0.45, blue: 0.5)

    static let bevelLight = Color(red: 0.2, green: 0.22, blue: 0.28)
    static let bevelDark = Color(red: 0.02, green: 0.03, blue: 0.04)
    static let pixelBorder = Color(red: 0.15, green: 0.17, blue: 0.2)
    static let pixelBorderHighlight = Color(red: 0.3, green: 0.33, blue: 0.38)

    static let destructive = Color(red: 0.88, green: 0.25, blue: 0.25)
    static let success = Color(red: 0.0, green: 0.78, blue: 0.83)
    static let warning = Color(red: 0.95, green: 0.6, blue: 0.15)

    static let cornerRadius: CGFloat = 0
    static let cornerRadiusSmall: CGFloat = 0
    static let borderWidth: CGFloat = 2
    static let spacing: CGFloat = 10
    static let spacingSmall: CGFloat = 6
    static let spacingLarge: CGFloat = 16
    static let gridUnit: CGFloat = 4

    static let titleFont: Font = .system(size: 20, weight: .bold, design: .monospaced)
    static let headlineFont: Font = .system(size: 14, weight: .semibold, design: .monospaced)
    static let bodyFont: Font = .system(size: 13, weight: .regular, design: .monospaced)
    static let captionFont: Font = .system(size: 11, weight: .regular, design: .monospaced)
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
                    .bevel(outset: true)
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

struct BevelModifier: ViewModifier {
    let outset: Bool

    func body(content: Content) -> some View {
        content.overlay(
            GeometryReader { g in
                let bw = AppTheme.borderWidth
                ZStack {
                    if outset {
                        VStack(spacing: 0) {
                            Rectangle().fill(AppTheme.bevelLight).frame(height: bw)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            Rectangle().fill(AppTheme.bevelLight).frame(width: bw)
                            Spacer()
                        }
                        VStack(spacing: 0) {
                            Spacer()
                            Rectangle().fill(AppTheme.bevelDark).frame(height: bw)
                        }
                        HStack(spacing: 0) {
                            Spacer()
                            Rectangle().fill(AppTheme.bevelDark).frame(width: bw)
                        }
                    } else {
                        VStack(spacing: 0) {
                            Rectangle().fill(AppTheme.bevelDark).frame(height: bw)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            Rectangle().fill(AppTheme.bevelDark).frame(width: bw)
                            Spacer()
                        }
                        VStack(spacing: 0) {
                            Spacer()
                            Rectangle().fill(AppTheme.bevelLight).frame(height: bw)
                        }
                        HStack(spacing: 0) {
                            Spacer()
                            Rectangle().fill(AppTheme.bevelLight).frame(width: bw)
                        }
                    }
                }
            }
        )
    }
}

extension View {
    func bevel(outset: Bool = true) -> some View {
        modifier(BevelModifier(outset: outset))
    }
}
