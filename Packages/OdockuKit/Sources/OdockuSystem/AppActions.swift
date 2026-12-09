import OdockuCore

/// Per-app actions behind the ring's context menu. All are best-effort no-ops when the app isn't running.
@MainActor
public protocol AppActions {
    func hide(_ app: AppItem)
    func quit(_ app: AppItem)
    func forceQuit(_ app: AppItem)
    func showInFinder(_ app: AppItem)
    /// True when `app` is the frontmost application.
    func isFrontmost(_ app: AppItem) -> Bool
}
