import AppKit

enum OdockuProcess {
    static let bundleID = "app.odocku.Odocku"
    static let serviceName = "app.odocku.Odocku.DockGuard"
    /// Only Odocku signed by our team may connect; a stray peer could otherwise hold the guard open.
    static let peerRequirement =
        "anchor apple generic and identifier \"\(bundleID)\" and certificate leaf[subject.OU] = \"5RGYZWDBKL\""

    /// Fresh snapshot; only trusted at helper startup (later, exits are seen via kqueue on these pids).
    static var runningPIDs: [pid_t] {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).map(\.processIdentifier)
    }
}
