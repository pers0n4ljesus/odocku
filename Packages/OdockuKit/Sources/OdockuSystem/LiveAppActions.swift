import AppKit
import OdockuCore

@MainActor
public struct LiveAppActions: AppActions {
    public init() {}

    private func running(_ app: AppItem) -> NSRunningApplication? {
        AppMonitor.pid(for: app).flatMap { NSRunningApplication(processIdentifier: $0) }
    }

    public func hide(_ app: AppItem) { _ = running(app)?.hide() }
    public func quit(_ app: AppItem) { _ = running(app)?.terminate() }
    public func forceQuit(_ app: AppItem) { _ = running(app)?.forceTerminate() }

    public func showInFinder(_ app: AppItem) {
        guard let url = app.url else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    public func isFrontmost(_ app: AppItem) -> Bool {
        guard let pid = AppMonitor.pid(for: app) else { return false }
        return NSWorkspace.shared.frontmostApplication?.processIdentifier == pid
    }
}
