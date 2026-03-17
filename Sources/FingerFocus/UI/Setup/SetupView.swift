import SwiftUI

struct SetupView: View {
    @EnvironmentObject var session: FocusSession
    @EnvironmentObject var permissions: PermissionService

    var onStart: () -> Void

    private let presets = [15, 25, 45, 60, 90]

    var body: some View {
        VStack {
            Spacer(minLength: 18)

            VStack(spacing: 18) {
                header
                spaceSection
                durationSection
                startButton
            }
            .frame(maxWidth: 390)

            Spacer(minLength: 18)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 10) {
            Text("macOS Focus Lock")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(AppTheme.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(AppTheme.accent.opacity(0.12))
                )

            Text("FingerFocus")
                .font(.system(size: 30, weight: .bold))

            Text("Lock in. Stay focused.")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    // MARK: - Space

    private var spaceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SpacePickerView(allowedSpaceIDs: $session.allowedSpaceIDs)

            Text("Choose the Spaces you want to allow during focus.")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(AppTheme.textMuted)
        }
        .compactCardStyle()
    }

    // MARK: - Duration

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Duration", systemImage: "timer")
                .font(AppTheme.headlineFont)

            Text("Pick a preset or set your own session length.")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(AppTheme.textMuted)

            HStack(spacing: 6) {
                ForEach(presets, id: \.self) { minutes in
                    presetButton(minutes)
                }
            }

            HStack(spacing: 8) {
                Text("Custom")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppTheme.textMuted)

                TextField("25", text: $session.customMinutes)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .frame(width: 64)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                            .fill(.ultraThinMaterial)
                    )
                    .onChange(of: session.customMinutes) {
                        if let mins = Int(session.customMinutes), mins > 0 {
                            session.durationMinutes = mins
                        }
                    }

                Text("minutes")
                    .font(AppTheme.captionFont)
                    .foregroundColor(AppTheme.textMuted)

                Spacer(minLength: 0)
            }
        }
        .compactCardStyle()
    }

    private func presetButton(_ minutes: Int) -> some View {
        let isSelected = session.durationMinutes == minutes && session.customMinutes.isEmpty
        return Button {
            session.durationMinutes = minutes
            session.customMinutes = ""
        } label: {
            Text("\(minutes)m")
                .font(.system(size: 12, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .fill(isSelected ? AppTheme.accent : AppTheme.accent.opacity(0.08))
                )
                .foregroundColor(isSelected ? .white : AppTheme.accent)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Start

    private var startButton: some View {
        VStack(spacing: 8) {
            Text(session.allowedSpaceIDs.isEmpty ? "Select at least one Space to begin." : "Ready when you are.")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(session.allowedSpaceIDs.isEmpty ? AppTheme.textMuted : AppTheme.success)

            PrimaryButton(
                "Start Full Focus",
                icon: "lock.fill",
                isDisabled: !permissions.allGranted || session.allowedSpaceIDs.isEmpty
            ) {
                onStart()
            }

            if !permissions.allGranted {
                Text("Permissions required — see above")
                    .font(AppTheme.captionFont)
                    .foregroundColor(AppTheme.destructive)
            }
        }
        .padding(.top, 2)
    }
}
