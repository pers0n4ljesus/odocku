import AppKit
import OdockuCore
import OdockuDesign

/// The ring panel covers only `canvas.rect` (see `RingCanvas`): the ring at first, grown for previews, stacks
/// and drags. Also the coordinate conversions between the panel and the overlay's screen coordinates.
extension RingPanelController {
    /// Sizes the panel to the ring (plus the pointer it grows from) for a new opening.
    func startCanvas(ringCenter center: CGPoint, pointer: CGPoint) {
        let margin = Double(model.geometry.slotSize * model.popScale) + Double(GlassTokens.Ring.canvasPadding)
        canvas.rect = RingCanvas.initial(
            ringCenter: center, radius: model.footprintRadius, pointer: pointer, margin: margin,
            screen: screenFrame.size)
        panel?.setFrame(RingCanvas.screenFrame(of: canvas.rect, on: screenFrame), display: false)
    }

    /// Grows the panel, for the rest of this opening, so `rect` (overlay coordinates) is visible.
    /// The overlay's offset and the window frame change in one display pass, so nothing on screen moves.
    func showOnCanvas(_ rect: CGRect) {
        guard isOpen, let panel else { return }
        let next = RingCanvas.grown(
            canvas.rect, toInclude: rect, padding: Double(GlassTokens.Ring.canvasPadding), screen: screenFrame.size)
        guard next != canvas.rect else { return }
        canvas.rect = next
        panel.setFrame(RingCanvas.screenFrame(of: next, on: screenFrame), display: true)
    }

    /// A dragged icon can go anywhere, so a drag shows the whole screen (an editing moment, not every opening).
    func showWholeScreenForDrag() {
        showOnCanvas(CGRect(origin: .zero, size: screenFrame.size))
    }

    /// A point in the panel's window coordinates (y up) in overlay coordinates (y down, screen-local).
    func overlayPoint(fromWindow point: NSPoint) -> CGPoint {
        CGPoint(x: canvas.rect.minX + point.x, y: canvas.rect.minY + canvas.rect.height - point.y)
    }

    /// An overlay point in the hosting view's (flipped) coordinates, e.g. to pop a menu there.
    func viewPoint(fromOverlay point: CGPoint) -> NSPoint {
        NSPoint(x: point.x - canvas.rect.minX, y: point.y - canvas.rect.minY)
    }

    /// Shows the key hints under the ring, unless the ring would cover them (opened near the bottom edge).
    func showHint(ringCenter center: CGPoint, alpha: CGFloat) {
        typealias H = GlassTokens.Hint
        let ringBottom = center.y + model.geometry.platterDiameter / 2
        guard ringBottom + H.ringClearance <= screenFrame.height - H.bottomMargin - H.height else { return }
        hint.show(on: screenFrame, alpha: alpha)
    }
}
