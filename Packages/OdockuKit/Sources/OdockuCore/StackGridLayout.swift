import Foundation

/// Rows and columns of the stack grid; extra rows scroll.
public struct StackGridLayout: Equatable, Sendable {
    public let columns: Int
    public let rows: Int
    public let visibleRows: Int
    public var scrolls: Bool { rows > visibleRows }

    public init(count: Int, maxColumns: Int, maxVisibleRows: Int) {
        let n = max(0, count)
        columns = min(n, max(1, maxColumns))
        rows = columns == 0 ? 0 : (n + columns - 1) / columns
        visibleRows = min(rows, max(1, maxVisibleRows))
    }

    /// Number of fixed-width columns that fit inside `innerWidth`.
    public static func columns(forWidth innerWidth: Double, cellWidth: Double) -> Int {
        max(1, Int((innerWidth / max(1, cellWidth)).rounded(.down)))
    }

    /// Clamps a resized explorer panel size to `[minSize, maxSize]`.
    public static func resizedSize(
        current: (width: Double, height: Double),
        delta: (width: Double, height: Double),
        minSize: (width: Double, height: Double),
        maxSize: (width: Double, height: Double)
    ) -> (width: Double, height: Double) {
        let upperW = max(minSize.width, maxSize.width)
        let upperH = max(minSize.height, maxSize.height)
        let width = min(max(current.width + delta.width, minSize.width), upperW)
        let height = min(max(current.height + delta.height, minSize.height), upperH)
        return (width, height)
    }
}
