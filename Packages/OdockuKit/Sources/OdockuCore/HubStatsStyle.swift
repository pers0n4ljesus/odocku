import Foundation

/// What the ring's hub shows while nothing is hovered.
public enum HubStatsStyle: String, CaseIterable, Sendable {
    /// Memory + GPU as fluid gauges.
    case fluid
    /// CPU, GPU and RAM as plain percentages.
    case text
    case off

    public static let `default`: HubStatsStyle = .fluid

    /// Reads `SettingsKey.hubStatsStyle`; missing or unknown → `.fluid`.
    public static func load(from defaults: UserDefaults = .standard) -> HubStatsStyle {
        defaults.string(forKey: SettingsKey.hubStatsStyle).flatMap(HubStatsStyle.init(rawValue:)) ?? .default
    }
}
