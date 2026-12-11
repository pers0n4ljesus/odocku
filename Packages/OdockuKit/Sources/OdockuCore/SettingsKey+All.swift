import Foundation

extension SettingsKey {
    /// Every key above. `SettingsSchema` must define each exactly once (enforced by a test), so add new keys here too.
    public static let all: [String] = [
        showInnerRing, middleClickTrigger, disabledApps, shortcut, shortcutBehaviour, ringAnchor, otherMouseButton,
        hotCorner, hideNativeDock, syncWithMacDock, ownPinnedApps, showWindowPreviews, previewHoverDelay,
        hubStatsStyle, stacksView, ringFullMode, notificationBadges,
        showInMenuBar, theme, ringBackground, glassAnimation, dimDesktop, reduceMotion, onboardingSeen,
        iconSize, magnification, magnificationAmount,
        showDownloads, showDocuments, showMinimisedWindows, showApplicationsFolder,
        showRecentApps, recentAppsCount, runningDots,
        thumbnailSize, includeMinimisedWindows, includeOtherSpaces, includeHiddenApps,
        closeFromPreview,
    ]
}
