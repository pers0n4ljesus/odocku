import Foundation

extension SettingsSchema {
    static let ring: [SettingDefinition] = [
        .double(SettingsKey.iconSize, RingGeometry.defaultSlot),
        .bool(SettingsKey.magnification, true),
        .double(SettingsKey.magnificationAmount, 1.6),
        .string(
            SettingsKey.ringFullMode, RingFullMode.default.rawValue, allowed: RingFullMode.allCases.map(\.rawValue)),
        .bool(SettingsKey.showInnerRing, true),
        .bool(SettingsKey.showDownloads, true),
        .bool(SettingsKey.showDocuments, true),
        .bool(SettingsKey.showApplicationsFolder, true),
        .json(SettingsKey.customFolders, keep: true),
        .bool(SettingsKey.showRecentApps, true),
        .int(SettingsKey.recentAppsCount, RingModel.Options().recentLimit),
        .string(
            SettingsKey.hubStatsStyle, HubStatsStyle.default.rawValue, allowed: HubStatsStyle.allCases.map(\.rawValue)),
        .bool(SettingsKey.showHubNetworkSpeed, true),
        .string(
            SettingsKey.stacksView, StackViewStyle.default.rawValue, allowed: StackViewStyle.allCases.map(\.rawValue)),
        .bool(SettingsKey.stackFileThumbnails, false),
        .json(SettingsKey.stackBackShortcut),
        .json(SettingsKey.stackForwardShortcut),
        .json(SettingsKey.stackZoomInShortcut),
        .json(SettingsKey.stackZoomOutShortcut),
        .double(SettingsKey.stackIconSize, StackExplorerShortcuts.defaultIconSize),
        .bool(SettingsKey.runningDots, true),
        .bool(SettingsKey.notificationBadges, true),
    ]
}
