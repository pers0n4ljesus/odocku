import Foundation

/// Which of an app's windows the previews list (Settings › Window Previews › Which windows).
public struct WindowFilter: Equatable, Sendable {
    public var includeMinimised: Bool
    public var includeOtherSpaces: Bool
    public var includeHiddenApps: Bool

    public init(includeMinimised: Bool = true, includeOtherSpaces: Bool = true, includeHiddenApps: Bool = true) {
        self.includeMinimised = includeMinimised
        self.includeOtherSpaces = includeOtherSpaces
        self.includeHiddenApps = includeHiddenApps
    }

    public func includes(_ window: WindowInfo) -> Bool {
        (includeMinimised || !window.isMinimized)
            && (includeOtherSpaces || window.isOnCurrentSpace)
            && (includeHiddenApps || !window.isAppHidden)
    }

    public func apply(_ windows: [WindowInfo]) -> [WindowInfo] { windows.filter(includes) }

    /// Reads the three `include*` settings; missing → true.
    public static func load(defaults: UserDefaults = .standard) -> WindowFilter {
        func flag(_ key: String) -> Bool { defaults.object(forKey: key) as? Bool ?? true }
        return WindowFilter(
            includeMinimised: flag(SettingsKey.includeMinimisedWindows),
            includeOtherSpaces: flag(SettingsKey.includeOtherSpaces),
            includeHiddenApps: flag(SettingsKey.includeHiddenApps))
    }
}
