import Foundation

/// The Dock-style fan: items rise in a column from the slot's centre line, bowing away from the ring.
/// Offsets are relative to the anchor (screen points, y down).
public enum StackFanLayout {
    public struct Item: Equatable, Sendable {
        public let index: Int
        /// Horizontal offset from the anchor column, signed in screen space (away from the ring).
        public let dx: Double
        /// Vertical offset from the anchor; 0 for the first item, negative (up) after.
        public let dy: Double
    }

    public struct Result: Equatable, Sendable {
        public let items: [Item]
        /// Which side of its icon each label sits on: the far side from the ring.
        public let labelSide: PreviewPanelLayout.Side
        /// Largest |dx|, for sizing the panel.
        public let maxOffset: Double
    }

    /// `count` includes every item shown (the Open in Finder chip too); it is capped at `maxItems`.
    public static func layout(count: Int, maxItems: Int, step: Double, bow: Double, side: PreviewPanelLayout.Side)
        -> Result
    {
        let n = max(0, min(count, maxItems))
        let sign: Double = side == .trailing ? 1 : -1
        let items = (0..<n).map { i in Item(index: i, dx: sign * bow * Double(i * i), dy: -Double(i) * step) }
        return Result(
            items: items, labelSide: side == .trailing ? .trailing : .leading,
            maxOffset: items.map { abs($0.dx) }.max() ?? 0)
    }

    /// How many entries fit: each takes `step`, plus one more slot for the Open in Finder chip.
    public static func fittingEntries(requested: Int, maxItems: Int, step: Double, availableHeight: Double) -> Int {
        let slots = max(0, Int((availableHeight / step).rounded(.down)))
        return max(0, min(requested, maxItems - 1, slots - 1))
    }

    /// The first item's centre y: the slot's, nudged so the whole column stays between the margins.
    public static func anchorY(slotY: Double, count: Int, step: Double, screenHeight: Double, margin: Double) -> Double {
        let rise = Double(max(0, count - 1)) * step
        let lowest = screenHeight - margin - step / 2
        let highest = margin + step / 2 + rise
        return min(max(slotY, highest), max(highest, lowest))
    }
}
