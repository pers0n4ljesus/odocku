import Foundation

extension SettingsSchema {
    /// General and Native Dock panes.
    static let general: [SettingDefinition] = [
        .bool(SettingsKey.launchAtLogin, false),
        .bool(SettingsKey.showInMenuBar, true),
        .string(SettingsKey.theme, "system", allowed: ["system", "light", "dark"]),
        .bool(SettingsKey.liquidGlassRing, true),
        .string(SettingsKey.reduceMotion, "system", allowed: ["system", "on", "off"]),
        .bool(SettingsKey.autoCheckUpdates, true),
        .bool(SettingsKey.hideNativeDock, false),
        .bool(SettingsKey.syncWithMacDock, true, keep: true),
        .json(SettingsKey.ownPinnedApps, keep: true),
        .bool(SettingsKey.onboardingSeen, false, keep: true),
    ]
}
