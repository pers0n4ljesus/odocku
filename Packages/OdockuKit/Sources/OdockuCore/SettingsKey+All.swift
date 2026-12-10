import Foundation

extension SettingsKey {
    /// Every key above. `SettingsSchema` must define each exactly once (enforced by a test), so add new keys here too.
    public static let all: [String] = [
        showInnerRing, middleClickTrigger, disabledApps, shortcut, shortcutBehaviour, ringAnchor, otherMouseButton,
        hotCorner, hideNativeDock, syncWithMacDock, ownPinnedApps, showWindowPreviews, previewHoverDelay,
        hubStatsStyle, stacksView, ringFullMode, notificationBadges,
        launchAtLogin, showInMenuBar, theme, liquidGlassRing, reduceMotion, autoCheckUpdates, trackpadGesture,
        ringSize, iconSize, magnification, magnificationAmount,
        showLaunchpad, showDownloads, showDocuments, showMinimisedWindows, showApplicationsFolder,
        showRecentApps, recentAppsCount, minimiseIntoAppIcon, runningDots, animateOpeningApps,
        thumbnailSize, showWindowTitles, includeMinimisedWindows, includeOtherSpaces, includeHiddenApps,
        clickAppWithWindows, closeFromPreview,
    ]
}
