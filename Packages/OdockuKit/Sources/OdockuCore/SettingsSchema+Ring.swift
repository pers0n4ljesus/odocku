import Foundation

extension SettingsSchema {
    static let ring: [SettingDefinition] = [
        .double(SettingsKey.ringSize, 1),
        .double(SettingsKey.iconSize, RingGeometry.defaultSlot),
        .bool(SettingsKey.magnification, true),
        .double(SettingsKey.magnificationAmount, 1.6),
        .string(SettingsKey.ringFullMode, RingFullMode.default.rawValue, allowed: RingFullMode.allCases.map(\.rawValue)),
        .bool(SettingsKey.showInnerRing, true),
        .bool(SettingsKey.showLaunchpad, true),
        .bool(SettingsKey.showDownloads, true),
        .bool(SettingsKey.showDocuments, true),
        .bool(SettingsKey.showMinimisedWindows, true),
        .bool(SettingsKey.showApplicationsFolder, true),
        .bool(SettingsKey.showRecentApps, true),
        .int(SettingsKey.recentAppsCount, RingModel.Options().recentLimit),
        .string(SettingsKey.hubStatsStyle, HubStatsStyle.default.rawValue, allowed: HubStatsStyle.allCases.map(\.rawValue)),
        .bool(SettingsKey.minimiseIntoAppIcon, false),
        .string(SettingsKey.stacksView, StackViewStyle.default.rawValue, allowed: StackViewStyle.allCases.map(\.rawValue)),
        .bool(SettingsKey.runningDots, true),
        .bool(SettingsKey.animateOpeningApps, true),
        .bool(SettingsKey.notificationBadges, true),
    ]
}
