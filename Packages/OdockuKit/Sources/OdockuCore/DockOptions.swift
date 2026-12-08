/// The system-wide Dock options Odocku exposes (Settings › Native Dock). macOS prefs are the source of truth;
/// Odocku keeps no copy of its own.
public struct DockOptions: Equatable, Sendable {
    public var minimizeEffect: MinimizeEffect
    public var titleBarDoubleClick: TitleBarDoubleClick
    /// Dock › "Show suggested and recent apps in Dock" (`com.apple.dock` `show-recents`, default true).
    public var showRecents: Bool

    public init(minimizeEffect: MinimizeEffect = .default,
                titleBarDoubleClick: TitleBarDoubleClick = .default,
                showRecents: Bool = true) {
        self.minimizeEffect = minimizeEffect
        self.titleBarDoubleClick = titleBarDoubleClick
        self.showRecents = showRecents
    }

    /// What applying `target` over `live` must do. Only changed values are written; only the Dock-domain
    /// keys need a Dock restart (the title-bar action is read by each app on double-click).
    public struct Changes: Equatable, Sendable {
        public var minimizeEffect: MinimizeEffect?
        public var titleBarDoubleClick: TitleBarDoubleClick?
        public var showRecents: Bool?
        public var restartDock: Bool { minimizeEffect != nil || showRecents != nil }
        public var isEmpty: Bool { !restartDock && titleBarDoubleClick == nil }
    }

    public static func changes(from live: DockOptions, to target: DockOptions) -> Changes {
        Changes(
            minimizeEffect: live.minimizeEffect == target.minimizeEffect ? nil : target.minimizeEffect,
            titleBarDoubleClick: live.titleBarDoubleClick == target.titleBarDoubleClick ? nil : target.titleBarDoubleClick,
            showRecents: live.showRecents == target.showRecents ? nil : target.showRecents)
    }
}
