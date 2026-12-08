import Foundation

/// What to do for one hide/restore request. `restartDock` is true exactly when `write != nil`.
public struct DockHidePlan: Equatable, Sendable {
    /// Values to write to `com.apple.dock` (nil keys are deleted); nil = leave prefs alone.
    public var write: DockAutohide?
    /// The originals to persist afterwards (nil = clear).
    public var saved: DockAutohide?
    public var restartDock: Bool { write != nil }
}

/// Pure decision logic for hiding and restoring the native Dock.
public enum DockHidePlanner {
    public static func hide(live: DockAutohide, saved: DockAutohide?) -> DockHidePlan {
        DockHidePlan(write: live == .hidden ? nil : .hidden, saved: saved ?? live.sanitized)
    }

    public static func restore(live: DockAutohide, saved: DockAutohide?) -> DockHidePlan {
        if let saved {
            let target = saved.sanitized
            return DockHidePlan(write: target == live ? nil : target, saved: nil)
        }
        if live.looksHidden { return DockHidePlan(write: live.sanitized, saved: nil) }
        return DockHidePlan(write: nil, saved: nil)
    }
}
