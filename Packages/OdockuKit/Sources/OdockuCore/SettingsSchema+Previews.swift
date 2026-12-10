import Foundation

extension SettingsSchema {
    static let previews: [SettingDefinition] = [
        .bool(SettingsKey.showWindowPreviews, true),
        .double(SettingsKey.previewHoverDelay, 0),
        .double(SettingsKey.thumbnailSize, ThumbnailSize.defaultWidth),
        .bool(SettingsKey.includeMinimisedWindows, true),
        .bool(SettingsKey.includeOtherSpaces, true),
        .bool(SettingsKey.includeHiddenApps, true),
        .string(SettingsKey.clickAppWithWindows, AppClickAction.default.rawValue, allowed: AppClickAction.allCases.map(\.rawValue)),
        .bool(SettingsKey.closeFromPreview, true),
    ]
}
