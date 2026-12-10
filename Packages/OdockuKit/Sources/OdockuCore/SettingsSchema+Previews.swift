import Foundation

extension SettingsSchema {
    static let previews: [SettingDefinition] = [
        .bool(SettingsKey.showWindowPreviews, true),
        .double(SettingsKey.previewHoverDelay, 0),
        .double(SettingsKey.thumbnailSize, 200),
        .bool(SettingsKey.showWindowTitles, false),
        .bool(SettingsKey.includeMinimisedWindows, true),
        .bool(SettingsKey.includeOtherSpaces, true),
        .bool(SettingsKey.includeHiddenApps, true),
        .string(SettingsKey.clickAppWithWindows, "bringAllForward", allowed: ["bringAllForward", "cycle", "appExpose"]),
        .bool(SettingsKey.closeFromPreview, true),
    ]
}
