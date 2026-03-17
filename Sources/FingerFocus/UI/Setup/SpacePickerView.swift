import SwiftUI

struct SpacePickerView: View {
    @Binding var allowedSpaceIDs: Set<UInt64>
    @State private var spaces: [SpaceInfo] = []

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacingSmall) {
            Label("Allowed Spaces", systemImage: "rectangle.on.rectangle")
                .font(AppTheme.headlineFont)

            if spaces.isEmpty {
                Text("No Spaces detected")
                    .font(AppTheme.captionFont)
                    .foregroundColor(AppTheme.textMuted)
                    .padding(.vertical, 12)
            } else {
                Menu {
                    ForEach(spaces) { space in
                        Button {
                            toggle(space.id)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: allowedSpaceIDs.contains(space.id) ? "checkmark.circle.fill" : "circle")
                                Text(space.label)
                                if space.id == SpaceManager.shared.activeSpaceID {
                                    Text("Current")
                                }
                            }
                        }
                    }
                    Divider()
                    Button("Refresh") {
                        refreshSpaces()
                    }
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(AppTheme.accent.opacity(0.12))
                                .frame(width: 34, height: 34)

                            Image(systemName: "rectangle.on.rectangle")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(AppTheme.accent)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(selectionTitle)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.primary)

                            Text(selectionSubtitle)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(AppTheme.textMuted)
                                .lineLimit(2)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(selectedSpaces.count)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(selectedSpaces.isEmpty ? AppTheme.textMuted : AppTheme.accent)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(selectedSpaces.isEmpty ? Color.white.opacity(0.04) : AppTheme.accent.opacity(0.14))
                                )

                            Image(systemName: "chevron.down")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(AppTheme.textMuted)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                            .fill(AppTheme.accent.opacity(0.07))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                            .stroke(AppTheme.accent.opacity(0.22), lineWidth: 1)
                    )
                }
                .menuStyle(.borderlessButton)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear { refreshSpaces() }
    }

    private var selectedSpaces: [SpaceInfo] {
        spaces.filter { allowedSpaceIDs.contains($0.id) }
    }

    private var selectionTitle: String {
        if selectedSpaces.isEmpty {
            return "Select allowed Spaces"
        }
        if selectedSpaces.count == 1 {
            return selectedSpaces.first?.label ?? "Select allowed Spaces"
        }
        return "\(selectedSpaces.count) Spaces selected"
    }

    private var selectionSubtitle: String {
        let labels = selectedSpaces.map(\.label)
        return labels.isEmpty ? "Choose one or more allowed Spaces" : labels.joined(separator: ", ")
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
