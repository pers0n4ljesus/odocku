import Foundation

/// Turns scroll-wheel events into page steps: one flick or notch run = one page. Pure.
public struct RingPageScroll: Sendable, Equatable {
    public enum Phase: Sendable { case began, changed, ended, momentum, discrete }

    /// Wheel notches (no gesture phases) step once this much has accumulated.
    public static let discreteThreshold = 1.0

    private var accumulated = 0.0
    private var fired = false

    public init() {}

    /// Feed one event's `scrollingDeltaY` (positive = content scrolled up). Returns +1 for the next page
    /// (scrolling down), -1 for the previous, 0 for none. Trackpad gestures step at most once per touch,
    /// and their momentum tail never steps.
    public mutating func feed(deltaY: Double, phase: Phase, threshold: Double) -> Int {
        switch phase {
        case .momentum:
            return 0
        case .began:
            accumulated = 0
            fired = false
        case .ended:
            accumulated = 0
            fired = false
            return 0
        case .changed, .discrete:
            break
        }
        guard deltaY != 0, !fired else { return 0 }
        if (accumulated < 0) != (deltaY < 0) { accumulated = 0 }
        accumulated += deltaY
        let limit = phase == .discrete ? Self.discreteThreshold : threshold
        guard abs(accumulated) >= limit else { return 0 }
        let step = accumulated < 0 ? 1 : -1
        accumulated = 0
        fired = phase != .discrete
        return step
    }
}
