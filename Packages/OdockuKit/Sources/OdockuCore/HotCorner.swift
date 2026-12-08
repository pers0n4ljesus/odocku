import Foundation

/// Screen corner that opens the ring when the pointer reaches it.
public enum HotCorner: String, CaseIterable, Sendable {
    case none
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight

    public static let `default`: HotCorner = .none

    /// Reads `SettingsKey.hotCorner`; missing or unknown → `.none`.
    public static func load(from defaults: UserDefaults = .standard) -> HotCorner {
        defaults.string(forKey: SettingsKey.hotCorner).flatMap(HotCorner.init(rawValue:)) ?? .default
    }
}
