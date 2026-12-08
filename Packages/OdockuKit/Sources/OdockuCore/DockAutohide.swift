import Foundation

/// The three `com.apple.dock` keys Odocku touches to hide the native Dock. `nil` means the key is absent.
public struct DockAutohide: Codable, Equatable, Sendable {
    public var autohide: Bool?
    public var delay: Double?
    public var timeModifier: Double?

    public init(autohide: Bool? = nil, delay: Double? = nil, timeModifier: Double? = nil) {
        self.autohide = autohide
        self.delay = delay
        self.timeModifier = timeModifier
    }

    /// Autohide-delay that keeps the Dock from ever revealing (seconds).
    public static let hiddenDelay = 1000.0
    /// Animation-time multiplier that removes the show/hide animation.
    public static let hiddenTimeModifier = 0.0
    /// Any delay above this is treated as "Odocku's hidden state", never a user preference.
    public static let hiddenDelayThreshold = 10.0

    public static let hidden = DockAutohide(autohide: true, delay: hiddenDelay, timeModifier: hiddenTimeModifier)

    /// True when the delay is so long the Dock is effectively unreachable.
    public var looksHidden: Bool {
        guard let delay else { return false }
        return delay > Self.hiddenDelayThreshold
    }

    /// A value safe to restore: if it still looks hidden, the delay and time modifier are dropped (keys deleted).
    public var sanitized: DockAutohide {
        guard looksHidden else { return self }
        return DockAutohide(autohide: autohide, delay: nil, timeModifier: nil)
    }
}
