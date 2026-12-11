import Foundation

extension SettingsSchema {
    /// General and Native Dock panes.
    static let general: [SettingDefinition] = [
        .bool(SettingsKey.showInMenuBar, true),
        .string(SettingsKey.theme, "system", allowed: ["system", "light", "dark"]),
        .string(SettingsKey.ringBackground, "glass", allowed: RingBackground.allCases.map(\.rawValue)),
        .string(SettingsKey.glassAnimation, "fade", allowed: GlassAnimation.allCases.map(\.rawValue)),
        .bool(SettingsKey.dimDesktop, true),
        .string(SettingsKey.reduceMotion, "system", allowed: ["system", "on", "off"]),
        .bool(SettingsKey.hideNativeDock, false),
        .bool(SettingsKey.syncWithMacDock, true, keep: true),
        .json(SettingsKey.ownPinnedApps, keep: true),
        .bool(SettingsKey.onboardingSeen, false, keep: true),
    ]
}
