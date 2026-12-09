import CoreGraphics
import OdockuCore

/// An app slot being dragged. `location` is in the ring's coordinate space.
struct RingDragState: Equatable {
    let app: AppItem
    /// Index in the pinned list; nil for recent/running apps.
    let from: Int?
    var location: CGPoint
    /// Pointer is outside the platter: releasing removes a pinned app.
    var isOutside = false
    /// Slot the app would take if dropped now; nil away from the outer band.
    var target: Int?

    var id: String { app.id }
}
