import AppKit

// Private CoreGraphics (SkyLight) bindings — stable across macOS 14+
@_silgen_name("CGSMainConnectionID")
private func CGSMainConnectionID() -> UInt32

@_silgen_name("CGSCopyManagedDisplaySpaces")
private func CGSCopyManagedDisplaySpaces(_ cid: UInt32) -> CFArray?

@_silgen_name("CGSGetActiveSpace")
private func CGSGetActiveSpace(_ cid: UInt32) -> UInt64

@_silgen_name("CGSManagedDisplaySetCurrentSpace")
private func CGSManagedDisplaySetCurrentSpace(_ cid: UInt32, _ display: CFString, _ spaceId: UInt64)

struct SpaceInfo: Identifiable, Hashable {
    let id: UInt64
    let uuid: String
    let type: SpaceType
    let label: String
    let icon: NSImage?
    let index: Int

    enum SpaceType: Int {
        case regular = 0
        case fullscreen = 4
    }
}

final class SpaceManager {
    static let shared = SpaceManager()

    private let conn: UInt32

    private init() {
        conn = CGSMainConnectionID()
    }

    var activeSpaceID: UInt64 {
        CGSGetActiveSpace(conn)
    }

    func switchToSpace(_ spaceID: UInt64) {
        guard let displayUUID = displayUUIDForSpace(spaceID) else { return }
        CGSManagedDisplaySetCurrentSpace(conn, displayUUID as CFString, spaceID)
    }

    private func displayUUIDForSpace(_ spaceID: UInt64) -> String? {
        guard let rawArray = CGSCopyManagedDisplaySpaces(conn) as? [[String: Any]] else { return nil }
        for displayDict in rawArray {
            guard let spaces = displayDict["Spaces"] as? [[String: Any]],
                  let displayID = displayDict["Display Identifier"] as? String else { continue }
            for spaceDict in spaces {
                if let id64 = extractID(spaceDict), id64 == spaceID {
                    return displayID
                }
            }
        }
        return nil
    }

    func allSpaces() -> [SpaceInfo] {
        guard let rawArray = CGSCopyManagedDisplaySpaces(conn) as? [[String: Any]] else {
            return []
        }

        var result: [SpaceInfo] = []

        for displayDict in rawArray {
            guard let spaces = displayDict["Spaces"] as? [[String: Any]] else { continue }

            for spaceDict in spaces {
                guard let id64 = extractID(spaceDict),
                      let uuid = spaceDict["uuid"] as? String else {
                    continue
                }

                let typeRaw = spaceDict["type"] as? Int ?? 0
                let isFullscreen = typeRaw == 4
                guard isFullscreen else { continue }

                var label: String
                var icon: NSImage? = nil

                if let resolved = resolveFullscreenApp(spaceDict: spaceDict) {
                    label = resolved.name
                    icon = resolved.icon
                } else {
                    label = "Fullscreen"
                }

                result.append(SpaceInfo(
                    id: id64,
                    uuid: uuid,
                    type: .fullscreen,
                    label: label,
                    icon: icon,
                    index: result.count + 1
                ))
            }
        }

        return result
    }

    private func extractID(_ dict: [String: Any]) -> UInt64? {
        if let n = dict["id64"] as? NSNumber {
            return n.uint64Value
        }
        if let n = dict["ManagedSpaceID"] as? NSNumber {
            return n.uint64Value
        }
        return nil
    }

    private func resolveFullscreenApp(spaceDict: [String: Any]) -> (name: String, icon: NSImage?)? {
        // Try pid directly from space dict
        if let pid = spaceDict["pid"] as? pid_t, pid > 0,
           let app = NSRunningApplication(processIdentifier: pid),
           let name = app.localizedName {
            return (name, app.icon)
        }

        // Try tiled/managed app pid (newer macOS)
        if let managed = spaceDict["ManagedSpaceOwnerPID"] as? pid_t, managed > 0,
           let app = NSRunningApplication(processIdentifier: managed),
           let name = app.localizedName {
            return (name, app.icon)
        }

        return nil
    }
}
