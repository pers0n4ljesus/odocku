import OdockuCore

/// Reads the macOS keyboard shortcut table so the recorder can warn before we claim a taken combo.
public protocol SystemShortcutsReader: Sendable {
    func read() -> [SystemShortcut]
}
