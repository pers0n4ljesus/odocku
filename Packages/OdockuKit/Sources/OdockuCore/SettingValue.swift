import Foundation

/// A stored setting value of one of the plain property-list types Odocku uses.
public enum SettingValue: Equatable, Sendable {
    case bool(Bool)
    case double(Double)
    case int(Int)
    case string(String)
    case stringArray([String])
}

/// What a setting holds. `.json` keys hold `Data` of JSON (`shortcut`, `ownPinnedApps`) and have no scalar default.
public enum SettingKind: Equatable, Sendable {
    case bool
    case double
    case int
    /// `allowed` nil accepts any string.
    case string(allowed: [String]?)
    case stringArray
    case json
}
