import Foundation

/// Odocku's own pinned-app list, used when "Keep in sync with macOS Dock" is off.
public enum PinnedAppsStore {
    /// nil when the user never imported or saved a list.
    public static func load(from defaults: UserDefaults = .standard) -> [AppItem]? {
        guard let data = defaults.data(forKey: SettingsKey.ownPinnedApps),
              let apps = try? JSONDecoder().decode([PinnedApp].self, from: data) else { return nil }
        return apps.map(\.item)
    }

    public static func save(_ items: [AppItem], to defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(items.map(PinnedApp.init)) else { return }
        defaults.set(data, forKey: SettingsKey.ownPinnedApps)
    }
}
