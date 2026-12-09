/// How Odocku opens the macOS app grid. On macOS 27 the Apps app's Launchpad toggle no longer shows anything,
/// so the grid is reached like the user does: Spotlight's shortcut, then ⌘1 for its Applications view.
public enum SpotlightAppsShortcut {
    /// Symbolic hotkey id of "Show Spotlight search".
    public static let spotlightID = 64
    /// ⌘1: Spotlight's Applications view.
    public static let appsView = KeyCombo(keyCode: 18, modifiers: .command)

    /// The user's Spotlight shortcut, or nil when it is disabled (or has no key). Ids the system list doesn't
    /// mention fall back to the macOS default (⌘Space).
    public static func spotlight(in shortcuts: [SystemShortcut]) -> KeyCombo? {
        let entry = shortcuts.first { $0.id == spotlightID }
            ?? ShortcutConflicts.defaults.first { $0.id == spotlightID }
        guard let entry, entry.enabled else { return nil }
        return entry.combo
    }
}
