import Foundation

extension UserDefaults {
    /// Stored value for `key`, or its default when unset or of a different type.
    public func value<V>(_ key: SettingKey<V>) -> V {
        object(forKey: key.name) as? V ?? key.defaultValue
    }

    public func set<V>(_ value: V, for key: SettingKey<V>) {
        set(value, forKey: key.name)
    }
}
