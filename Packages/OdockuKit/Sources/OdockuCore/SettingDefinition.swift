import Foundation

/// One entry of `SettingsSchema`.
public struct SettingDefinition: Equatable, Sendable {
    public let key: String
    public let kind: SettingKind
    /// nil for `.json` kinds (their default lives in the store that owns them).
    public let defaultValue: SettingValue?
    /// True for keys that "Reset" leaves alone (the user's pinned items and the sync switch that shows them).
    public let keepOnReset: Bool

    public init(key: String, kind: SettingKind, defaultValue: SettingValue?, keepOnReset: Bool = false) {
        self.key = key
        self.kind = kind
        self.defaultValue = defaultValue
        self.keepOnReset = keepOnReset
    }

    static func bool(_ key: String, _ value: Bool, keep: Bool = false) -> SettingDefinition {
        .init(key: key, kind: .bool, defaultValue: .bool(value), keepOnReset: keep)
    }
    static func double(_ key: String, _ value: Double) -> SettingDefinition {
        .init(key: key, kind: .double, defaultValue: .double(value))
    }
    static func int(_ key: String, _ value: Int) -> SettingDefinition {
        .init(key: key, kind: .int, defaultValue: .int(value))
    }
    static func string(_ key: String, _ value: String, allowed: [String]? = nil) -> SettingDefinition {
        .init(key: key, kind: .string(allowed: allowed), defaultValue: .string(value))
    }
    static func stringArray(_ key: String, _ value: [String] = []) -> SettingDefinition {
        .init(key: key, kind: .stringArray, defaultValue: .stringArray(value))
    }
    static func json(_ key: String, keep: Bool = false) -> SettingDefinition {
        .init(key: key, kind: .json, defaultValue: nil, keepOnReset: keep)
    }
}
