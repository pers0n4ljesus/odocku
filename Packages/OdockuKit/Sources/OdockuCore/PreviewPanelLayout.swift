import Foundation

/// Where the preview panel goes relative to the ring (overlay-local points, y down).
/// The panel sits beside the ring, never over it: beyond the platter and the popped icon, plus a gap.
public enum PreviewPanelLayout {
    public enum Side: Equatable, Sendable { case leading, trailing }

    public struct Placement: Equatable, Sendable {
        public let x: Double
        public let y: Double
        public let width: Double
        public let height: Double
        /// The side of the ring the panel is on; the tail is on the opposite edge of the panel.
        public let side: Side
        /// Tail tip's y inside the panel (0 = top), clamped clear of the corners.
        public let tailY: Double
        /// True when the requested width did not fit on either side and `width` was reduced.
        public let isNarrowed: Bool

        /// The panel's edge that faces the ring (the tail tip).
        public var nearEdgeX: Double { side == .trailing ? x : x + width }
    }

    public static func place(
        screen: (width: Double, height: Double),
        ringCenter: (x: Double, y: Double),
        platterRadius: Double,
        slotCenter: (x: Double, y: Double),
        slotHalfExtent: Double,
        panel: (width: Double, height: Double),
        gap: Double,
        margin: Double,
        tailInset: Double
    ) -> Placement {
        let preferred: Side = slotCenter.x >= ringCenter.x ? .trailing : .leading
        // Ring plus popped icon: the span the panel must clear.
        let rightEdge = max(ringCenter.x + platterRadius, slotCenter.x + slotHalfExtent) + gap
        let leftEdge = min(ringCenter.x - platterRadius, slotCenter.x - slotHalfExtent) - gap
        let roomTrailing = screen.width - margin - rightEdge
        let roomLeading = leftEdge - margin
        func room(_ side: Side) -> Double { side == .trailing ? roomTrailing : roomLeading }

        var side = preferred
        if room(side) < panel.width {
            let other: Side = side == .trailing ? .leading : .trailing
            side = room(other) >= panel.width ? other : (room(other) > room(side) ? other : side)
        }
        let available = max(0, room(side))
        let width = min(panel.width, available)
        let height = min(panel.height, max(0, screen.height - 2 * margin))
        let x = side == .trailing ? rightEdge : leftEdge - width
        let y = min(max(slotCenter.y - height / 2, margin), max(margin, screen.height - margin - height))
        let lo = min(tailInset, height / 2)
        let tailY = min(max(slotCenter.y - y, lo), height - lo)
        return Placement(x: x, y: y, width: width, height: height, side: side, tailY: tailY, isNarrowed: width < panel.width)
    }
}
