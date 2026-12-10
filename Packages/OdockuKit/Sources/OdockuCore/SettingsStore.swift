import Foundation

/// Typed access to every setting in `SettingsSchema` over an injected `UserDefaults`:
/// default registration, JSON export/import (`SettingsStore+Transfer`) and reset.
public struct SettingsStore {
    public static let fileFormat = "odocku-settings"
    public static let fileVersion = 1

    let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    /// Registers every scalar default so `bool(forKey:)` and friends are right while a key is absent.
    /// Call first thing at launch, before anything reads settings.
    public func registerDefaults() {
        var registered: [String: Any] = [:]
        for definition in SettingsSchema.all {
            if let value = definition.defaultValue { registered[definition.key] = value.jsonObject }
        }
        defaults.register(defaults: registered)
    }

    /// Removes every setting except those that survive a reset (own pinned apps, sync switch).
    /// The caller restores the native Dock afterwards (`hideNativeDock` is back to its default, false).
    public func reset() {
        for definition in SettingsSchema.all where !definition.keepOnReset {
            defaults.removeObject(forKey: definition.key)
        }
    }

    /// The stored value when present and of the right type, else the schema default. nil for `.json` kinds.
    func effectiveValue(of definition: SettingDefinition) -> SettingValue? {
        if let stored = defaults.object(forKey: definition.key),
           let value = SettingValue.parse(stored, kind: definition.kind).value { return value }
        return definition.defaultValue
    }
}
