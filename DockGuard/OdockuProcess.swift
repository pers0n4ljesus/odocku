import AppKit

enum OdockuProcess {
    static let bundleID = "app.odocku.Odocku"
    static let serviceName = "app.odocku.Odocku.DockGuard"
    /// Only a process identifying as Odocku may connect; a stray peer could otherwise hold the guard open.
    /// Identifier-only so ad-hoc signed release builds (no Apple certificate) are accepted too.
    static let peerRequirement = "identifier \"\(bundleID)\""

    /// Fresh snapshot; only trusted at helper startup (later, exits are seen via kqueue on these pids).
    static var runningPIDs: [pid_t] {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).map(\.processIdentifier)
    }
}
