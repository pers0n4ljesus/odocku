import CoreGraphics
import OdockuCore

/// Single-frame window captures for hover previews. Needs Screen Recording; never prompts for it.
/// Returns nil without permission, for minimised windows (the UI shows the app icon) and on any error.
///
/// `session` is the ring's session number (`RingPanelController.thumbnailSession`). Calls carry it so the order
/// in which they reach the actor doesn't matter: a newer session drops everything older, stale calls get nil.
public protocol ThumbnailService: Sendable {
    func thumbnail(
        for window: WindowInfo, maxPoints: (width: Double, height: Double), scale: Double, session: Int
    ) async -> CGImage?
    func prefetch(
        _ windows: [WindowInfo], maxPoints: (width: Double, height: Double), scale: Double, session: Int
    ) async
    /// `session` has ended (the ring hid): drops the cache and shareable content, cancels in-flight captures.
    func endSession(_ session: Int) async
}
