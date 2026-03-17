import AppKit
import Combine

final class ActiveAppMonitor {
    var onAppChanged: ((NSRunningApplication) -> Void)?
    var onSpaceChanged: (() -> Void)?

    private var appObserver: NSObjectProtocol?
    private var spaceObserver: NSObjectProtocol?

    func start() {
        stop()

        appObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else {
                return
            }
            self?.onAppChanged?(app)
        }

        spaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.onSpaceChanged?()
        }
    }

    func stop() {
        if let o = appObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(o)
        }
        if let o = spaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(o)
        }
        appObserver = nil
        spaceObserver = nil
    }

    static var frontmostApp: NSRunningApplication? {
        NSWorkspace.shared.frontmostApplication
    }

    deinit {
        stop()
    }
}
