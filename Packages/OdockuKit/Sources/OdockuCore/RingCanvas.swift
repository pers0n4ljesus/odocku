import Foundation

/// The part of the screen the ring panel covers, in overlay coordinates (points, y down, origin at the
/// screen's top-left).
///
/// A transparent panel costs a backing surface of its own size, and while the ring animates Core Animation
/// renders it in-process, two surfaces deep: a full-screen panel peaked at ~134 MB on a 5K-pixel display.
/// So the panel starts around the ring and only grows, for this opening, when something must show outside
/// it (window previews, a stack, an icon dragged off the ring).
public enum RingCanvas {
    /// The square around the ring (`radius` plus `margin` for popped icons, badges and shadows), together
    /// with the pointer the ring grows out of. Clamped to the screen, in whole points.
    public static func initial(
        ringCenter: CGPoint, radius: Double, pointer: CGPoint, margin: Double, screen: CGSize
    ) -> CGRect {
        let extent = radius + margin
        let ring = CGRect(x: ringCenter.x - extent, y: ringCenter.y - extent, width: 2 * extent, height: 2 * extent)
        let withPointer = ring.union(CGRect(x: pointer.x, y: pointer.y, width: 0, height: 0).insetBy(dx: -1, dy: -1))
        return clamped(withPointer, to: screen)
    }

    /// `current` grown to hold `rect` plus `padding`; never shrinks and never leaves the screen.
    public static func grown(_ current: CGRect, toInclude rect: CGRect, padding: Double, screen: CGSize) -> CGRect {
        guard !rect.isNull, !rect.isEmpty else { return current }
        return clamped(current.union(rect.insetBy(dx: -padding, dy: -padding)), to: screen)
    }

    /// Converts an overlay rect to global AppKit coordinates (y up) for a screen whose frame is `screenFrame`.
    public static func screenFrame(of canvas: CGRect, on screenFrame: CGRect) -> CGRect {
        CGRect(
            x: screenFrame.minX + canvas.minX, y: screenFrame.maxY - canvas.maxY,
            width: canvas.width, height: canvas.height)
    }

    private static func clamped(_ rect: CGRect, to screen: CGSize) -> CGRect {
        let bounds = CGRect(origin: .zero, size: screen)
        let clipped = rect.integral.intersection(bounds)
        return clipped.isNull ? bounds : clipped
    }
}
