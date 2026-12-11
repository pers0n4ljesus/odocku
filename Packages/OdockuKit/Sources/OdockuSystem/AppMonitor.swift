import AppKit
import OdockuCore

/// Running-application snapshot. Opening apps lives in `AppLauncher`.
@MainActor
public enum AppMonitor {
    /// Starts the event-driven running-apps list (one ~12 ms read). Optional: the first query starts it too.
    public static func startTracking() { _ = RegularAppsTracker.shared }

    /// Regular (Dock-visible) running apps, Finder first, then launch order.
    public static func runningApps() -> [AppItem] {
        let items = RegularAppsTracker.shared.apps.map { app in
            AppItem(
                id: app.bundleIdentifier ?? app.bundleURL?.path ?? "\(app.processIdentifier)",
                name: app.localizedName ?? "App",
                url: app.bundleURL,
                isRunning: true)
        }
        return items.sorted { lhs, _ in lhs.id == "com.apple.finder" }
    }

    /// Process id of the running app behind `item` (bundle identifier, else bundle path).
    public static func pid(for item: AppItem) -> Int32? {
        let apps = NSWorkspace.shared.runningApplications
        let match =
            apps.first { $0.bundleIdentifier == item.id }
            ?? item.url.flatMap { url in apps.first { $0.bundleURL?.path == url.path } }
        return match?.processIdentifier
    }
}
