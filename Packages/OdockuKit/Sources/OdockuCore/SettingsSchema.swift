import Foundation

/// Every setting Odocku owns, with its type and default. macOS-owned Dock options are deliberately absent.
public enum SettingsSchema {
    public static let all: [SettingDefinition] = general + activation + ring + previews

    public static func definition(for key: String) -> SettingDefinition? { byKey[key] }

    private static let byKey: [String: SettingDefinition] =
        Dictionary(all.map { ($0.key, $0) }, uniquingKeysWith: { first, _ in first })
}
