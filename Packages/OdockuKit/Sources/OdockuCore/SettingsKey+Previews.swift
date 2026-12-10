import Foundation

/// Window Previews pane additions (the rest live in `SettingsKey.swift`).
extension SettingsKey {
    /// Double points, default 200 (`GlassTokens.Preview.thumbnailWidth`). Thumbnail width.
    public static let thumbnailSize = "thumbnailSize"
    /// Bool, default false. Show the window title under each thumbnail.
    public static let showWindowTitles = "showWindowTitles"
    /// Bool, default true. Include minimised windows.
    public static let includeMinimisedWindows = "includeMinimisedWindows"
    /// Bool, default true. Include windows on other Spaces.
    public static let includeOtherSpaces = "includeOtherSpaces"
    /// Bool, default true. Include windows of hidden apps.
    public static let includeHiddenApps = "includeHiddenApps"
    /// String: "bringAllForward" | "cycle" | "appExpose", default "bringAllForward". What clicking an app with windows does.
    public static let clickAppWithWindows = "clickAppWithWindows"
    /// Bool, default true. Show a close button on a hovered preview.
    public static let closeFromPreview = "closeFromPreview"
}
