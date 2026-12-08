import OdockuCore

/// Read-only access to the user's Dock configuration.
public protocol DockPrefsReading: Sendable {
    func readItems() -> DockItems
}
