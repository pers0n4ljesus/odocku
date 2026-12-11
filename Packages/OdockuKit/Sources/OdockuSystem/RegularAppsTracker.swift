import AppKit

/// The running regular (Dock-visible) apps in launch order, kept current by events instead of being
/// re-listed on every ring opening.
///
/// `NSWorkspace.runningApplications` hands out fresh objects, and the first property read on each one
/// (`activationPolicy` for ~80 processes) costs ~12 ms: a quarter of the 50 ms first-frame budget. The
/// apps kept here are retained, so their properties are read once. Updates are event-driven only:
/// launch and quit notifications, KVO on the policy of kept apps (regular → accessory), and activation
/// of an app not kept yet (accessory → regular; such apps activate when they show a window).
@MainActor
final class RegularAppsTracker {
    static let shared = RegularAppsTracker()

    private(set) var apps: [NSRunningApplication] = []
    private var observations: [pid_t: NSKeyValueObservation] = [:]
    private var tokens: [NSObjectProtocol] = []

    private init() {
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular { keep(app) }
        observe(NSWorkspace.didLaunchApplicationNotification) { $0.addIfRegular($1) }
        observe(NSWorkspace.didActivateApplicationNotification) { $0.addIfRegular($1) }
        observe(NSWorkspace.didTerminateApplicationNotification) { $0.remove($1.processIdentifier) }
    }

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
        guard observations[app.processIdentifier] == nil, !app.isTerminated, app.activationPolicy == .regular
        else { return }
        keep(app)
    }

    private func keep(_ app: NSRunningApplication) {
        let pid = app.processIdentifier
        apps.append(app)
        observations[pid] = app.observe(\.activationPolicy) { [weak self] app, _ in
            guard app.activationPolicy != .regular else { return }
            // KVO may arrive on any thread; the list is main-actor state.
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.remove(pid) } }
        }
    }

    private func remove(_ pid: pid_t) {
        apps.removeAll { $0.processIdentifier == pid }
        observations[pid] = nil
    }
}
