import Foundation

/// UserDefaults keys for user settings. The Settings window (M6) binds to these with `@AppStorage`.
public enum SettingsKey {
    /// Bool, default true. Off: inner items join the outer ring before the Bin (`wire-01b-inner-ring-off.png`).
    public static let showInnerRing = "showInnerRing"

    /// Bool, default true. Middle mouse button opens the ring at the pointer.
    public static let middleClickTrigger = "middleClickTrigger"
    /// [String] of bundle IDs, default empty. Mouse triggers pass through untouched while one of these is frontmost.
    public static let disabledApps = "disabledApps"

    /// JSON-encoded `KeyCombo?`. Absent → ⌥Space; `null` → no shortcut. Use `ShortcutStore`.
    public static let shortcut = "shortcut"

    /// String (`ShortcutBehaviour` raw value), default "toggle". Whether the shortcut toggles the ring or peeks while held.
    public static let shortcutBehaviour = "shortcutBehaviour"

    /// String (`RingAnchor` raw value), default "pointer". Where the ring opens: at the pointer or the screen centre.
    public static let ringAnchor = "ringAnchor"

    /// String (`OtherMouseButton` raw value), default "none". An extra mouse button (4 or 5) that opens the ring.
    public static let otherMouseButton = "otherMouseButton"

    /// String (`HotCorner` raw value), default "none". Screen corner that opens the ring.
    public static let hotCorner = "hotCorner"

    /// Bool, default false. Hide the native macOS Dock while Odocku runs (see `DockController`).
    public static let hideNativeDock = "hideNativeDock"

    /// Bool, default true. On: the ring reads the macOS Dock live. Off: it uses Odocku's own pinned list.
    public static let syncWithMacDock = "syncWithMacDock"

    /// JSON `[PinnedApp]`, absent until the user imports. Odocku's own pinned apps when sync is off. Use `PinnedAppsStore`.
    public static let ownPinnedApps = "ownPinnedApps"

    /// Bool, default true. Hovering a running app shows its window previews.
    public static let showWindowPreviews = "showWindowPreviews"

    /// Double seconds, default 0.25. Hover time on an app before its previews appear.
    /// (Double seconds, default 0.)
    public static let previewHoverDelay = "previewHoverDelay"
}

extension SettingsKey {
    /// `HubStatsStyle` raw value, default fluid. What the hub shows while nothing is hovered (sampled ~1 Hz only while the ring is open).
    public static let hubStatsStyle = "hubStatsStyle"
}

extension SettingsKey {
    /// `StackViewStyle` raw value, default fan. How Downloads, Documents and Applications open on click.
    public static let stacksView = "stacksView"
}

extension SettingsKey {
    /// `RingFullMode` raw value, default secondRing. What the ring does when it is too full for the screen.
    public static let ringFullMode = "ringFullMode"
}

extension SettingsKey {
    /// Bool, default true (read with `object(forKey:) as? Bool ?? true`). Dock-style notification badges on ring icons (read ~1 Hz only while the ring is open).
    public static let notificationBadges = "notificationBadges"
}
