import Foundation

/// What clicking a running app with open windows does.
public enum AppClickAction: String, CaseIterable, Sendable {
    /// Activates the app: all its windows come forward.
    case bringAllForward
    /// Focuses the app's next window after the frontmost one.
    case cycle

    public static let `default`: AppClickAction = .bringAllForward

    /// Reads `SettingsKey.clickAppWithWindows`; missing or unknown → `.bringAllForward`.
    public static func load(defaults: UserDefaults = .standard) -> AppClickAction {
        defaults.string(forKey: SettingsKey.clickAppWithWindows).flatMap(AppClickAction.init(rawValue:)) ?? .default
    }
}
