import Foundation

/// Settings stored as JSON `Data`. Validates and canonicalises them for export/import.
enum SettingsJSONValues {
    /// Canonical bytes if `data` is a valid value for `key`, else nil.
    static func normalised(_ data: Data, for key: String) -> Data? {
        switch key {
        case SettingsKey.shortcut:
            // `KeyCombo?` so a stored `null` (shortcut cleared) stays valid.
            // Not `try?`: it would flatten a decoded `null` into a failure.
            do { return try JSONEncoder().encode(JSONDecoder().decode(KeyCombo?.self, from: data)) } catch {
                return nil
            }
        case SettingsKey.ownPinnedApps:
            guard let value = try? JSONDecoder().decode([PinnedApp].self, from: data) else { return nil }
            return try? JSONEncoder().encode(value)
        case SettingsKey.customFolders:
            guard let value = try? JSONDecoder().decode([CustomFolder].self, from: data) else { return nil }
            return try? JSONEncoder().encode(CustomFolderStore.sanitized(value))
        case SettingsKey.stackBackShortcut, SettingsKey.stackForwardShortcut, SettingsKey.stackZoomInShortcut,
            SettingsKey.stackZoomOutShortcut:
            guard let value = try? JSONDecoder().decode(KeyCombo.self, from: data) else { return nil }
            return try? JSONEncoder().encode(value)
        default:
            return nil
        }
    }

    /// The value as a nested JSON object for the export file.
    static func exported(from defaults: UserDefaults, key: String) -> Any? {
        let data: Data?
        switch key {
        case SettingsKey.shortcut: data = try? JSONEncoder().encode(ShortcutStore.load(from: defaults))
        case SettingsKey.stackBackShortcut, SettingsKey.stackForwardShortcut, SettingsKey.stackZoomInShortcut,
            SettingsKey.stackZoomOutShortcut:
            if let kind = StackExplorerShortcuts.kind(forSettingsKey: key) {
                data = try? JSONEncoder().encode(StackExplorerShortcuts.load(kind, from: defaults))
            } else {
                data = nil
            }
        default: data = defaults.data(forKey: key).flatMap { normalised($0, for: key) }
        }
        guard let data else { return nil }
        return try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    }

    /// Canonical stored bytes for a JSON object from an import file.
    static func stored(from object: Any, key: String) -> Data? {
        guard JSONSerialization.isValidJSONObject(object) || object is NSNull,
            let raw = try? JSONSerialization.data(withJSONObject: object, options: .fragmentsAllowed)
        else { return nil }
        return normalised(raw, for: key)
    }
}
