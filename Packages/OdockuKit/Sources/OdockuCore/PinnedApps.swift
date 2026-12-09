import Foundation

public enum PinnedApps {
    public static func isPinned(_ app: AppItem, in pinned: [AppItem]) -> Bool {
        pinned.contains { $0.id == app.id }
    }

    /// Unpins `app` if present (order kept), else appends it at the end.
    public static func toggling(_ app: AppItem, in pinned: [AppItem]) -> [AppItem] {
        if isPinned(app, in: pinned) { return pinned.filter { $0.id != app.id } }
        return pinned + [app]
    }
}
