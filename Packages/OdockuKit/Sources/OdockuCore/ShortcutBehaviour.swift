import Foundation

/// How the global shortcut drives the ring.
public enum ShortcutBehaviour: String, CaseIterable, Sendable {
    /// Press to open, press again to close.
    case toggle
    /// Ring shows while the shortcut is held; releasing launches the hovered app.
    case holdToPeek

    public static let `default`: ShortcutBehaviour = .toggle

    /// Reads `SettingsKey.shortcutBehaviour`; missing or unknown → `.toggle`.
    public static func load(from defaults: UserDefaults = .standard) -> ShortcutBehaviour {
        defaults.string(forKey: SettingsKey.shortcutBehaviour).flatMap(ShortcutBehaviour.init(rawValue:)) ?? .default
    }
}
