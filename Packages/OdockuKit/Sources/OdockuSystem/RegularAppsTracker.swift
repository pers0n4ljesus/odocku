import AppKit

/// The running regular (Dock-visible) apps in launch order, kept current by events instead of being
/// re-listed on every ring opening.
///
/// `NSWorkspace.runningApplications` hands out fresh objects, and the first property read on each one
/// (`activationPolicy` for ~80 processes) costs ~12 ms: a quarter of the 50 ms first-frame budget. The
/// apps kept here are retained, so their properties are read once. Updates are event-driven only:
/// launch and quit notifications, and activation of an app not kept yet (accessory → regular; such apps
/// activate when they show a window). A kept app that turns accessory is filtered out on read.
///
/// No KVO on `NSRunningApplication`: AppKit mutates those objects inside its own LaunchServices callback,
/// and observers added/removed around app launch and quit crashed it (`runningApplicationNotificationCallback`).
@MainActor
final class RegularAppsTracker {
    static let shared = RegularAppsTracker()

    private var kept: [NSRunningApplication] = []
    private var tokens: [NSObjectProtocol] = []

    private init() {
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular { keep(app) }
        observe(NSWorkspace.didLaunchApplicationNotification) { $0.addIfRegular($1) }
        observe(NSWorkspace.didActivateApplicationNotification) { $0.addIfRegular($1) }
        observe(NSWorkspace.didTerminateApplicationNotification) { $0.remove($1.processIdentifier) }
    }

    /// Live regular apps in launch order.
    var apps: [NSRunningApplication] { kept.filter { !$0.isTerminated && $0.activationPolicy == .regular } }

    private func observe(
        _ name: Notification.Name, _ handle: @escaping @MainActor (RegularAppsTracker, NSRunningApplication) -> Void
    ) {
        tokens.append(
            NSWorkspace.shared.notificationCenter.addObserver(forName: name, object: nil, queue: .main) {
                [weak self] note in
                guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else {
                    return
                }
                MainActor.assumeIsolated { self.map { handle($0, app) } }
            })
    }

    private func addIfRegular(_ app: NSRunningApplication) {
        let pid = app.processIdentifier
        guard !kept.contains(where: { $0.processIdentifier == pid }), !app.isTerminated,
            app.activationPolicy == .regular
        else { return }
        keep(app)
    }

    private func keep(_ app: NSRunningApplication) { kept.append(app) }

    private func remove(_ pid: pid_t) { kept.removeAll { $0.processIdentifier == pid } }
}
