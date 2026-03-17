import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func setSessionWindowHidden(_ hidden: Bool) {
        DispatchQueue.main.async {
            let regularWindows = NSApp.windows.filter { !($0 is NSPanel) }
            // #region agent log
            dbg("mainWindow-visibility", [
                "hidden": hidden,
                "windowCount": regularWindows.count,
                "visibleCount": regularWindows.filter(\.isVisible).count
            ], hyp: "WIN")
            // #endregion

            if hidden {
                regularWindows.forEach { $0.orderOut(nil) }
            } else {
                NSApp.activate(ignoringOtherApps: true)
                regularWindows.first?.makeKeyAndOrderFront(nil)
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
