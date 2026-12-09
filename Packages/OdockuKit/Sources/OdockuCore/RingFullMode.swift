import Foundation

/// What the ring does when its apps would not fit the screen.
public enum RingFullMode: String, CaseIterable, Sendable {
    /// A second, concentric ring around the first; the rest overflow onto it.
    case secondRing
    /// Pages of apps, changed with the scroll wheel; the Bin and inner items stay on every page.
    case pages

    public static let `default`: RingFullMode = .secondRing

    /// Reads `SettingsKey.ringFullMode`; missing or unknown → `.secondRing`.
    public static func load(defaults: UserDefaults = .standard) -> RingFullMode {
        defaults.string(forKey: SettingsKey.ringFullMode).flatMap(RingFullMode.init(rawValue:)) ?? .default
    }
}
