import Foundation

/// An extra mouse button that opens the ring, for mice without a middle click.
public enum OtherMouseButton: String, CaseIterable, Sendable {
    case none
    case button4
    case button5

    public static let `default`: OtherMouseButton = .none

    /// CGEvent `mouseEventButtonNumber` (0-based: Button 4 = 3, Button 5 = 4); nil for `.none`.
    public var cgButtonNumber: Int64? {
        switch self {
        case .none: nil
        case .button4: 3
        case .button5: 4
        }
    }

    /// Reads `SettingsKey.otherMouseButton`; missing or unknown → `.none`.
    public static func load(from defaults: UserDefaults = .standard) -> OtherMouseButton {
        defaults.string(forKey: SettingsKey.otherMouseButton).flatMap(OtherMouseButton.init(rawValue:)) ?? .default
    }
}
