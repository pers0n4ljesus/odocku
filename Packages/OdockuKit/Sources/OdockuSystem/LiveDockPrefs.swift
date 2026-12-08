import CoreFoundation
import OdockuCore

/// Reads `com.apple.dock` via CFPreferences. Never writes.
public struct LiveDockPrefs: DockPrefsReading {
    public init() {}

    public func readItems() -> DockItems {
        let domain = "com.apple.dock" as CFString
        CFPreferencesAppSynchronize(domain)
        func value(_ key: String) -> Any? { CFPreferencesCopyAppValue(key as CFString, domain) }
        return DockTileParser.items(
            persistentApps: value("persistent-apps"),
            recentApps: value("recent-apps"),
            showRecents: value("show-recents"),
            tileSize: value("tilesize"))
    }
}
