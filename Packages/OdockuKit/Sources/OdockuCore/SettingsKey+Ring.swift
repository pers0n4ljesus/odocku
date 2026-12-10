import Foundation

/// Ring pane (layout, contents, indicators).
extension SettingsKey {
    /// Double, default 1. Ring scale multiplier on top of the content-fitted size (1 = fitted).
    public static let ringSize = "ringSize"
    /// Double points, default 48 (`RingGeometry.defaultSlot`). Outer-ring slot size; clamped to `RingGeometry.minSlot...maxSlot`.
    public static let iconSize = "iconSize"
    /// Bool, default true. Dock-style magnification of the hovered icon.
    public static let magnification = "magnification"
    /// Double scale, default 1.6 (`GlassTokens.Ring.popScale`). How far a magnified icon grows.
    public static let magnificationAmount = "magnificationAmount"

    /// Bool, default true. Inner ring item: Launchpad.
    public static let showLaunchpad = "showLaunchpad"
    /// Bool, default true. Inner ring item: Downloads stack.
    public static let showDownloads = "showDownloads"
    /// Bool, default true. Inner ring item: Documents stack.
    public static let showDocuments = "showDocuments"
    /// Bool, default true. Inner ring item: minimised windows.
    public static let showMinimisedWindows = "showMinimisedWindows"
    /// Bool, default true. Inner ring item: Applications folder.
    public static let showApplicationsFolder = "showApplicationsFolder"

    /// Bool, default true. Show running, unpinned apps after the pinned ones.
    public static let showRecentApps = "showRecentApps"
    /// Int, default 3 (`RingModel.Options.recentLimit`). How many recent apps to show.
    public static let recentAppsCount = "recentAppsCount"
    /// Bool, default false. Minimise windows into their app's icon.
    public static let minimiseIntoAppIcon = "minimiseIntoAppIcon"
    /// Bool, default true. Dot under running apps.
    public static let runningDots = "runningDots"
    /// Bool, default true. Icon pulses while an app opens.
    public static let animateOpeningApps = "animateOpeningApps"
}
