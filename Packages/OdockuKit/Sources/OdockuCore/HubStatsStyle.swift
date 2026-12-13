import Foundation

/// What the ring's hub shows while nothing is hovered.
public enum HubStatsStyle: String, CaseIterable, Sendable {
    /// CPU, GPU and RAM as plain percentages.
    case text
    case off

    public static let `default`: HubStatsStyle = .text

    /// Reads `SettingsKey.hubStatsStyle`; missing or unknown → `.text`.
    public static func load(from defaults: UserDefaults = .standard) -> HubStatsStyle {
        defaults.string(forKey: SettingsKey.hubStatsStyle).flatMap(HubStatsStyle.init(rawValue:)) ?? .default
    }
}
