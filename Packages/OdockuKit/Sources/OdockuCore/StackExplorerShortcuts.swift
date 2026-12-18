import Foundation

/// Configurable explorer actions inside open folder stacks.
public enum StackExplorerShortcutKind: String, CaseIterable, Sendable {
    case back
    case forward
    case zoomIn
    case zoomOut
}

/// Default shortcuts, UserDefaults persistence, and thumbnail sizing for stack explorer navigation.
public enum StackExplorerShortcuts {
    public static let minIconSize: Double = 32
    public static let maxIconSize: Double = 112
    public static let defaultIconSize: Double = 48
    public static let iconSizeStep: Double = 8

    public static func defaultCombo(for kind: StackExplorerShortcutKind) -> KeyCombo {
        switch kind {
        case .back: KeyCombo(keyCode: 33, modifiers: .command)  // ⌘ [
        case .forward: KeyCombo(keyCode: 30, modifiers: .command)  // ⌘ ]
        case .zoomIn: KeyCombo(keyCode: 24, modifiers: .command)  // ⌘ =
        case .zoomOut: KeyCombo(keyCode: 27, modifiers: .command)  // ⌘ -
        }
    }

    public static func settingsKey(for kind: StackExplorerShortcutKind) -> String {
        switch kind {
        case .back: SettingsKey.stackBackShortcut
        case .forward: SettingsKey.stackForwardShortcut
        case .zoomIn: SettingsKey.stackZoomInShortcut
        case .zoomOut: SettingsKey.stackZoomOutShortcut
        }
    }

    public static func kind(forSettingsKey key: String) -> StackExplorerShortcutKind? {
        switch key {
        case SettingsKey.stackBackShortcut: .back
        case SettingsKey.stackForwardShortcut: .forward
        case SettingsKey.stackZoomInShortcut: .zoomIn
        case SettingsKey.stackZoomOutShortcut: .zoomOut
        default: nil
        }
    }

    public static func load(_ kind: StackExplorerShortcutKind, from defaults: UserDefaults = .standard) -> KeyCombo {
        guard let data = defaults.data(forKey: settingsKey(for: kind)),
            let combo = try? JSONDecoder().decode(KeyCombo.self, from: data)
        else {
            return defaultCombo(for: kind)
        }
        return combo
    }

    /// Saves `combo`, or removes the key when `nil` to reset back to the default shortcut.
    public static func save(
        _ combo: KeyCombo?, for kind: StackExplorerShortcutKind, to defaults: UserDefaults = .standard
    ) {
        let key = settingsKey(for: kind)
        guard let combo else {
            defaults.removeObject(forKey: key)
            return
        }
        guard let data = try? JSONEncoder().encode(combo) else { return }
        defaults.set(data, forKey: key)
    }

    public static func matches(
        _ kind: StackExplorerShortcutKind, keyCode: UInt32, modifiers: KeyCombo.Modifiers,
        from defaults: UserDefaults = .standard
    ) -> Bool {
        let combo = load(kind, from: defaults)
        return combo.keyCode == keyCode && combo.modifiers == modifiers
    }

    public static func clampedIconSize(_ value: Double) -> Double {
        guard value.isFinite else { return defaultIconSize }
        return min(max(value, minIconSize), maxIconSize)
    }

    public static func loadIconSize(from defaults: UserDefaults = .standard) -> Double {
        guard defaults.object(forKey: SettingsKey.stackIconSize) != nil else { return defaultIconSize }
        return clampedIconSize(defaults.double(forKey: SettingsKey.stackIconSize))
    }

    public static func saveIconSize(_ size: Double, to defaults: UserDefaults = .standard) {
        defaults.set(clampedIconSize(size), forKey: SettingsKey.stackIconSize)
    }

    public static func cellSize(forIconSize iconSize: Double) -> (width: Double, height: Double) {
        let clamped = clampedIconSize(iconSize)
        return (clamped + 44, clamped + 40)
    }
}
