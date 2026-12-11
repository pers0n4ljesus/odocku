import Foundation

/// General pane (Startup, Appearance, Updates).
extension SettingsKey {
    /// Bool, default false. Start Odocku when the user logs in.
    public static let launchAtLogin = "launchAtLogin"
    /// Bool, default true. Off: the menu bar icon is hidden; pressing the shortcut twice opens Settings.
    public static let showInMenuBar = "showInMenuBar"
    /// String: "system" | "light" | "dark", default "system". Matches `Theme` raw values.
    public static let theme = "theme"
    /// Bool, default true. Off: the ring is solid instead of Liquid Glass (faster).
    public static let liquidGlassRing = "liquidGlassRing"
    /// String: "system" | "on" | "off", default "system". On: the ring fades instead of scaling and spinning.
    public static let reduceMotion = "reduceMotion"
    /// Bool, default true. Check for updates daily.
    public static let autoCheckUpdates = "autoCheckUpdates"
    /// Bool, default false. The welcome guide was shown (closed, skipped or finished); it opens once on first launch.
    public static let onboardingSeen = "onboardingSeen"
}
