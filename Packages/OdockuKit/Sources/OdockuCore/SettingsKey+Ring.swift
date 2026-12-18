import Foundation

/// Ring pane (layout, contents, indicators).
extension SettingsKey {
    /// Double points, default 48 (`RingGeometry.defaultSlot`). Outer-ring slot size; clamped to `RingGeometry.minSlot...maxSlot`.
    public static let iconSize = "iconSize"
    /// Bool, default true. Dock-style magnification of the hovered icon.
    public static let magnification = "magnification"
    /// Double scale, default 1.6 (`GlassTokens.Ring.popScale`). How far a magnified icon grows.
    public static let magnificationAmount = "magnificationAmount"

    /// Bool, default true. Inner ring item: Downloads stack.
    public static let showDownloads = "showDownloads"
    /// Bool, default true. Inner ring item: Documents stack.
    public static let showDocuments = "showDocuments"
    /// Bool, default true. Inner ring item: Applications folder (replaced Launchpad).
    public static let showApplicationsFolder = "showApplicationsFolder"
    /// JSON `[CustomFolder]`, up to 5 user-pinned folders shown in the inner ring.
    public static let customFolders = "customFolders"

    /// Bool, default true. Show running, unpinned apps after the pinned ones.
    public static let showRecentApps = "showRecentApps"
    /// Int, default 3 (`RingModel.Options.recentLimit`). How many recent apps to show.
    public static let recentAppsCount = "recentAppsCount"
    /// Bool, default true. Dot under running apps.
    public static let runningDots = "runningDots"
    /// Bool, default true. Live download/upload throughput in the centre hub.
    public static let showHubNetworkSpeed = "showHubNetworkSpeed"
    /// Bool, default false. Show Quick Look file thumbnails instead of file icons in stacks.
    public static let stackFileThumbnails = "stackFileThumbnails"
    /// JSON `KeyCombo`, default `⌘[`. Back shortcut inside open folder stacks.
    public static let stackBackShortcut = "stackBackShortcut"
    /// JSON `KeyCombo`, default `⌘]`. Forward shortcut inside open folder stacks.
    public static let stackForwardShortcut = "stackForwardShortcut"
    /// JSON `KeyCombo`, default `⌘=`. Increase thumbnail size inside open folder stacks.
    public static let stackZoomInShortcut = "stackZoomInShortcut"
    /// JSON `KeyCombo`, default `⌘-`. Decrease thumbnail size inside open folder stacks.
    public static let stackZoomOutShortcut = "stackZoomOutShortcut"
    /// Double points, default 48 (`StackExplorerShortcuts.defaultIconSize`). Clamped to `32...112`.
    public static let stackIconSize = "stackIconSize"
}
