import Foundation

/// UserDefaults keys for user settings. The Settings window (M6) binds to these with `@AppStorage`.
public enum SettingsKey {
    /// Bool, default true. Off: inner items join the outer ring before the Bin (`wire-01b-inner-ring-off.png`).
    public static let showInnerRing = "showInnerRing"
}
