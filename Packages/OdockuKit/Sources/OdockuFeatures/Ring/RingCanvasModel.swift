import CoreGraphics
import Observation

/// The rect of the screen the ring panel shows this opening (overlay coordinates, see `RingCanvas`).
/// `RingOverlayView` lays out in screen coordinates and shifts by `rect.origin`, so the layout code never
/// needs to know how big the panel is.
@MainActor
@Observable
final class RingCanvasModel {
    var rect: CGRect = .zero
}
