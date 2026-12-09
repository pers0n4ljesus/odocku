import OdockuCore

/// Lists and controls other apps' windows via CoreGraphics + AX. Needs Accessibility; every action
/// returns false (and listings are empty) without it.
@MainActor
public protocol WindowService {
    /// Windows of one app: on this Space first (front to back), then other Spaces, then minimised.
    func windows(forPID pid: Int32) -> [WindowInfo]
    /// Minimised windows across all regular running apps.
    func minimizedWindows() -> [WindowInfo]
    func focus(_ window: WindowInfo) -> Bool
    func minimize(_ window: WindowInfo) -> Bool
    func close(_ window: WindowInfo) -> Bool
}
