import SwiftUI

struct SetupView: View {
    @EnvironmentObject var session: FocusSession
    @EnvironmentObject var permissions: PermissionService

    var onStart: () -> Void

    private let presets = [15, 25, 45, 60, 90]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            header
            spaceSection
            durationSection
            Spacer(minLength: 4)
            startButtonSection
            permissionSection
        }
        .frame(maxWidth: 280, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, AppTheme.spacing)
        .padding(.top, 12)
        .padding(.bottom, 12)
        .onAppear {
            if !permissions.allGranted {
                permissions.startPolling()
            }
        }
    }

    // MARK: - Permission (secondary, compact)

    private var permissionSection: some View {
        HStack(spacing: 8) {
            Image(systemName: permissionIcon)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(permissionIconColor)
            Text(permissionStatusText.uppercased())
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(permissionIconColor)
            Spacer(minLength: 0)
            if !permissions.allGranted {
                Button("Grant") { permissions.requestAccessibility() }
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.accent)
                Button("Check") { permissions.checkAll() }
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.textMuted)
                Button("Skip") { permissions.skipPermissionCheck() }
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                .fill(AppTheme.surfaceInset)
                .bevel(outset: false)
        )
    }

    private var permissionIcon: String {
        if permissions.manualOverride { return "arrow.forward.circle" }
        if permissions.accessibilityGranted { return "checkmark.circle.fill" }
        return "hand.raised"
    }

    private var permissionIconColor: Color {
        if permissions.manualOverride { return AppTheme.textMuted }
        if permissions.accessibilityGranted { return AppTheme.success }
        return AppTheme.textSecondary
    }

    private var permissionStatusText: String {
        if permissions.manualOverride { return "Skipped" }
        if permissions.accessibilityGranted { return "Granted" }
        return "Required"
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("FINGERFOCUS")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(AppTheme.accent)
                .tracking(3)
            HStack(spacing: 0) {
                Rectangle().fill(AppTheme.accent).frame(height: 2).frame(width: 40)
                Rectangle().fill(AppTheme.accent.opacity(0.4)).frame(height: 2).frame(maxWidth: .infinity)
            }
        }
        .fixedSize(horizontal: true, vertical: true)
    }

    // MARK: - Space

    private var spaceSection: some View {
        SpacePickerView(allowedSpaceIDs: $session.allowedSpaceIDs)
    }

    // MARK: - Duration

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("TIME")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(AppTheme.textMuted)
                .tracking(1)

            HStack(spacing: 6) {
                ForEach(presets, id: \.self) { minutes in
                    presetButton(minutes)
                }
                customDurationControl
            }
        }
    }

    private var customDurationControl: some View {
        HStack(spacing: 6) {
            Text("CUSTOM")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(AppTheme.textMuted)
                .frame(width: 44, alignment: .leading)
            AdaptiveMinutesField(text: $session.customMinutes, placeholder: "25", showBackground: false) {
                if let mins = Int(session.customMinutes), mins > 0 {
                    session.durationMinutes = mins
                }
            }
            .frame(width: 44)
            Text("min")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(AppTheme.textMuted)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                .fill(AppTheme.surfaceInset)
                .bevel(outset: false)
        )
    }

    private func presetButton(_ minutes: Int) -> some View {
        let isSelected = session.durationMinutes == minutes && session.customMinutes.isEmpty
        return Button {
            session.durationMinutes = minutes
            session.customMinutes = ""
        } label: {
            Text("\(minutes)m")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(isSelected ? .black : AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .fill(isSelected ? AppTheme.accent : AppTheme.surfaceInset)
                        .bevel(outset: !isSelected)
                )
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Start

    private var isDeployDisabled: Bool {
        !permissions.allGranted || session.allowedSpaceIDs.isEmpty
    }

    private var deployDisabledReason: String {
        if !permissions.allGranted { return "Grant permission to start" }
        if session.allowedSpaceIDs.isEmpty { return "Select at least one target" }
        return ""
    }

    private var readyStatusText: String {
        let targetNames = SpaceManager.shared.allSpaces()
            .filter { session.allowedSpaceIDs.contains($0.id) }
            .map(\.label)
        let targetStr = targetNames.isEmpty ? "—" : targetNames.joined(separator: " • ")
        let durationStr: String
        if session.customMinutes.isEmpty {
            durationStr = "\(session.durationMinutes) min"
        } else if let m = Int(session.customMinutes), m > 0 {
            durationStr = "\(m) min"
        } else {
            durationStr = "\(session.durationMinutes) min"
        }
        return "\(targetStr) • \(durationStr)"
    }

    private var startButtonSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !isDeployDisabled {
                Text("READY: \(readyStatusText)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.success)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            PrimaryButton(
                "START",
                icon: "play.fill",
                isDisabled: isDeployDisabled
            ) {
                onStart()
            }
            if isDeployDisabled {
                Text(deployDisabledReason)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
    }
}

// MARK: - Adaptive Minutes Field

private struct AdaptiveMinutesField: View {
    @Binding var text: String
    let placeholder: String
    var showBackground: Bool = true
    let onChange: () -> Void

    private let font = Font.system(size: 13, weight: .medium, design: .monospaced)

    var body: some View {
        ZStack(alignment: .leading) {
            Text(displayText)
                .font(font)
                .hidden()
                .padding(.horizontal, 8)
                .padding(.vertical, 6)

            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(font)
                .frame(minWidth: 24)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
        }
        .modifier(ConditionalBackground(show: showBackground))
        .fixedSize(horizontal: true, vertical: false)
        .onChange(of: text) { _, _ in
            onChange()
        }
    }

    private var displayText: String {
        text.isEmpty ? placeholder : text
    }
}

private struct ConditionalBackground: ViewModifier {
    let show: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if show {
            content.background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                    .fill(AppTheme.surfaceInset)
                    .bevel(outset: false)
            )
        } else {
            content
        }
    }
}
