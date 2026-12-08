import AppKit
import OdockuCore

/// Running-application snapshot. Event-driven observation (launch/terminate) lands in M1.
@MainActor
public enum AppMonitor {
    /// Regular (Dock-visible) running apps, Finder first, then launch order.
    public static func runningApps() -> [AppItem] {
        let apps = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
        let items = apps.map { app in
            AppItem(
                id: app.bundleIdentifier ?? app.bundleURL?.path ?? "\(app.processIdentifier)",
                name: app.localizedName ?? "App",
                url: app.bundleURL,
                isRunning: true)
        }
        return items.sorted { lhs, _ in lhs.id == "com.apple.finder" }
    }

    /// Activates the app if running, otherwise launches it.
    public static func open(_ item: AppItem) {
        if let running = NSRunningApplication.runningApplications(withBundleIdentifier: item.id).first {
            running.activate()
        } else if let url = item.url {
            NSWorkspace.shared.openApplication(at: url, configuration: .init())
        }
    }
}
