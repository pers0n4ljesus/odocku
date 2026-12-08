import Foundation

/// Loads and saves the global shortcut. Key absent → `.default`; stored JSON `null` → cleared by the user.
public enum ShortcutStore {
    public static func load(from defaults: UserDefaults = .standard) -> KeyCombo? {
        guard let data = defaults.data(forKey: SettingsKey.shortcut) else { return .default }
        // Not `try?`: it would flatten a stored `null` (cleared) into a decode failure.
        do { return try JSONDecoder().decode(KeyCombo?.self, from: data) } catch { return .default }
    }

    public static func save(_ combo: KeyCombo?, to defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(combo) else { return }
        defaults.set(data, forKey: SettingsKey.shortcut)
    }
}
