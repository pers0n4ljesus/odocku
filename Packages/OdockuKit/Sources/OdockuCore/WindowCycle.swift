import Foundation

/// Picks the window "Cycle windows" focuses next.
public enum WindowCycle {
    /// The window after `frontID` in a stable (window id) order, wrapping around. `windows` is front to back:
    /// without a usable `frontID` (app not frontmost, or its front window isn't listed) the frontmost window wins.
    /// Nil when there are no windows.
    public static func next(in windows: [WindowInfo], frontID: UInt32?) -> WindowInfo? {
        guard let first = windows.first else { return nil }
        guard let frontID, windows.contains(where: { $0.id == frontID }) else { return first }
        let ordered = windows.sorted { $0.id < $1.id }
        guard let index = ordered.firstIndex(where: { $0.id == frontID }) else { return first }
        return ordered[(index + 1) % ordered.count]
    }
}
