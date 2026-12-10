import OdockuCore

/// Reads and applies the system-wide Dock options (minimise effect, title-bar double-click, recents, minimise into app icon).
public protocol DockOptionsService: Sendable {
    func read() -> DockOptions
    /// Writes only what differs from the live prefs; restarts the Dock at most once, and only for Dock keys.
    func apply(_ options: DockOptions)
}
