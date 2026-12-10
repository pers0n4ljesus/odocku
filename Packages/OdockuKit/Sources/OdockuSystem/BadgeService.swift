import Foundation

/// Reads the Dock's notification badges. Synchronous; call off the main thread.
public protocol BadgeService: Sendable {
    /// App bundle URL to badge label. Empty when unreadable (no Accessibility permission, Dock not running).
    func badges() -> [URL: String]
}
