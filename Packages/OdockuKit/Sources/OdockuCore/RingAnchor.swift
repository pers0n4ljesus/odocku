import Foundation

/// Where the ring opens.
public enum RingAnchor: String, CaseIterable, Sendable {
    /// Centred on the pointer, clamped to stay on screen.
    case pointer
    /// Centre of the screen the pointer is on.
    case screenCentre

    public static let `default`: RingAnchor = .pointer

    /// Reads `SettingsKey.ringAnchor`; missing or unknown → `.pointer`.
    public static func load(from defaults: UserDefaults = .standard) -> RingAnchor {
        defaults.string(forKey: SettingsKey.ringAnchor).flatMap(RingAnchor.init(rawValue:)) ?? .default
    }
}
