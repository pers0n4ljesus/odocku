import Foundation

/// A typed, persisted setting. The `name` is the on-disk UserDefaults key and must stay stable.
public struct SettingKey<Value: Sendable>: Sendable {
    public let name: String
    public let defaultValue: Value

    public init(name: String, defaultValue: Value) {
        self.name = name
        self.defaultValue = defaultValue
    }
}

extension SettingKey where Value == Bool {
    /// Hide the ring after the user opens an app from it.
    public static let closeAfterOpeningApp = SettingKey(name: "closeAfterOpeningApp", defaultValue: true)
}
