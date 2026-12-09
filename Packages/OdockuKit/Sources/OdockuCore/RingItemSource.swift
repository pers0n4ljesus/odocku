import Foundation

/// Chooses where the ring's pinned apps come from. Recents, showRecents and tileSize always come from the Dock.
public enum RingItemSource {
    public static func effective(dock: DockItems, syncWithDock: Bool, ownPinned: [AppItem]?) -> DockItems {
        guard !syncWithDock, let ownPinned else { return dock }
        var items = dock
        items.pinned = ownPinned
        return items
    }

    /// Reads `SettingsKey.syncWithMacDock`; absent → true.
    public static func syncEnabled(defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: SettingsKey.syncWithMacDock) as? Bool ?? true
    }
}
