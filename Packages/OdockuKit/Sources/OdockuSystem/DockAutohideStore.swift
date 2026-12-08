import OdockuCore

/// Reads and writes the Dock's autohide preferences and restarts the Dock so they take effect.
public protocol DockAutohideStore: Sendable {
    func read() -> DockAutohide
    /// Writes the values; nil keys are deleted.
    func write(_ value: DockAutohide)
    func restartDock()
    /// True when a configuration profile forces any of the keys, so writes would have no effect.
    var isManaged: Bool { get }
}
