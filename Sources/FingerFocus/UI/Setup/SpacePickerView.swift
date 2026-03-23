import SwiftUI

struct SpacePickerView: View {
    @Binding var allowedSpaceIDs: Set<UInt64>
    @State private var spaces: [SpaceInfo] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text("TARGET")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppTheme.textMuted)
                    .tracking(1)
                Spacer(minLength: 0)
                Button("Refresh") { refreshSpaces() }
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.textMuted)
            }
            .padding(.bottom, 4)

            if spaces.isEmpty {
                Text("No targets detected")
                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                    .foregroundColor(AppTheme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(spaces) { space in
                        targetRow(space)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .fill(AppTheme.surfaceDark)
                        .bevel(outset: true)
                )
            }
        }
        .onAppear { refreshSpaces() }
    }

    private func targetRow(_ space: SpaceInfo) -> some View {
        let isSelected = allowedSpaceIDs.contains(space.id)
        let isCurrent = space.id == SpaceManager.shared.activeSpaceID

        return Button {
            toggle(space.id)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? AppTheme.accent : AppTheme.textMuted)
                    .frame(width: 12, alignment: .center)

                Text(space.label)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(isSelected ? .primary : AppTheme.textMuted)
                    .lineLimit(1)
                    .truncationMode(.tail)

                if isCurrent {
                    Text("•")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AppTheme.textMuted)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func toggle(_ id: UInt64) {
        if allowedSpaceIDs.contains(id) {
            if allowedSpaceIDs.count > 1 {
                allowedSpaceIDs.remove(id)
            }
        } else {
            allowedSpaceIDs.insert(id)
        }
    }

    private func refreshSpaces() {
        spaces = SpaceManager.shared.allSpaces()
        allowedSpaceIDs = allowedSpaceIDs.intersection(Set(spaces.map(\.id)))

        if allowedSpaceIDs.isEmpty,
           let currentVisibleSpace = spaces.first(where: { $0.id == SpaceManager.shared.activeSpaceID }) {
            allowedSpaceIDs.insert(currentVisibleSpace.id)
        }
    }
}
