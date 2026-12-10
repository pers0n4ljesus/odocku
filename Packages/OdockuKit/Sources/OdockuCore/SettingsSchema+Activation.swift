import Foundation

extension SettingsSchema {
    static let activation: [SettingDefinition] = [
        .json(SettingsKey.shortcut),
        .string(SettingsKey.shortcutBehaviour, ShortcutBehaviour.default.rawValue,
                allowed: ShortcutBehaviour.allCases.map(\.rawValue)),
        .bool(SettingsKey.middleClickTrigger, true),
        .string(SettingsKey.otherMouseButton, OtherMouseButton.default.rawValue,
                allowed: OtherMouseButton.allCases.map(\.rawValue)),
        .string(SettingsKey.trackpadGesture, "off"),
        .string(SettingsKey.hotCorner, HotCorner.default.rawValue, allowed: HotCorner.allCases.map(\.rawValue)),
        .string(SettingsKey.ringAnchor, RingAnchor.default.rawValue, allowed: RingAnchor.allCases.map(\.rawValue)),
        .stringArray(SettingsKey.disabledApps),
    ]
}
