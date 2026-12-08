import AppKit

/// The running Dock process.
enum DockProcess {
    static let bundleID = "com.apple.dock"

    /// SIGTERM the Dock (same as `killall Dock`); launchd relaunches it and it rereads its prefs.
    static func restart() {
        for app in NSRunningApplication.runningApplications(withBundleIdentifier: bundleID) {
            kill(app.processIdentifier, SIGTERM)
        }
    }
}
