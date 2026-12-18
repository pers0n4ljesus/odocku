import CoreGraphics
import Foundation

/// Asynchronous Quick Look file thumbnails for stack entries, cached per ring session.
///
/// `session` is the ring's session number (`RingPanelController.thumbnailSession`). Stale calls from an ended
/// session return `nil`, and `endSession` clears the cache and cancels in-flight generation requests.
public protocol FileThumbnailService: Sendable {
    func thumbnail(for url: URL, maxPoints: Double, scale: Double, session: Int) async -> CGImage?
    /// `session` has ended (the ring hid): drops cached thumbnails and cancels in-flight requests.
    func endSession(_ session: Int) async
}
