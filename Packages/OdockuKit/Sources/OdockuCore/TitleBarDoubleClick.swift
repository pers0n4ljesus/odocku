/// Desktop & Dock › "Double-click a window's title bar to" (global `AppleActionOnDoubleClick`).
public enum TitleBarDoubleClick: String, CaseIterable, Sendable {
    /// Raw values are exactly what System Settings writes.
    case fill = "Fill", zoom = "Maximize", minimize = "Minimize", nothing = "None"

    /// macOS 15+ default when the key is absent.
    public static let `default` = TitleBarDoubleClick.fill

    /// Reads the modern key, falling back to the legacy `AppleMiniaturizeOnDoubleClick` bool.
    public init(action: Any?, legacyMiniaturize: Any?) {
        if let raw = action as? String, let value = TitleBarDoubleClick(rawValue: raw) {
            self = value
        } else if (legacyMiniaturize as? Bool) == true {
            self = .minimize
        } else {
            self = .default
        }
    }

    /// Value for the legacy key, kept consistent so older apps agree.
    public var legacyMiniaturize: Bool { self == .minimize }
}
