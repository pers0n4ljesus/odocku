import Foundation

/// General pane (Startup, Appearance, Updates). Launch at login is not a setting: `SMAppService` is the source of truth.
extension SettingsKey {
    /// Bool, default true. Off: the menu bar icon is hidden; pressing the shortcut twice opens Settings.
    public static let showInMenuBar = "showInMenuBar"
    /// String: "system" | "light" | "dark", default "system". Matches `Theme` raw values.
    public static let theme = "theme"
    /// String: "glass" | "solid" | "none", default "glass". Matches `RingBackground` raw values.
    public static let ringBackground = "ringBackground"
    /// String: "fade" | "grow", default "fade". Matches `GlassAnimation` raw values; only used with glass.
    public static let glassAnimation = "glassAnimation"
    /// Bool, default true. Dims the desktop behind the open ring (its own window, no measurable memory cost).
    public static let dimDesktop = "dimDesktop"
    /// Bool, replaced by `ringBackground` 2026-12-12 (off → "solid"). Not in the schema; migrated at launch.
    public static let legacyLiquidGlassRing = "liquidGlassRing"
    /// String: "system" | "on" | "off", default "system". On: the ring fades instead of scaling and spinning.
    public static let reduceMotion = "reduceMotion"
    /// Bool, default false. The welcome guide was shown (closed, skipped or finished); it opens once on first launch.
    public static let onboardingSeen = "onboardingSeen"
}
