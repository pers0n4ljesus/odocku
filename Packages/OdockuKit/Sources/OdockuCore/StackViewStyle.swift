import Foundation

/// How a stack opens (user setting; the Settings control arrives in M6).
public enum StackViewStyle: String, CaseIterable, Sendable {
    case fan, grid, list

    public static let `default`: StackViewStyle = .fan

    /// Reads `SettingsKey.stacksView`; missing or unknown → `.fan`.
    public static func load(defaults: UserDefaults = .standard) -> StackViewStyle {
        defaults.string(forKey: SettingsKey.stacksView).flatMap(StackViewStyle.init(rawValue:)) ?? .default
    }
}
