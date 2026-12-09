import Foundation

/// Tile arrangement of the window preview panel: one row up to 5 windows, two rows from 6 (DESIGN Interactions 6).
/// Tiles fill column by column, so a 2-row grid scrolls horizontally in reading-friendly pairs.
public struct PreviewGrid: Equatable, Sendable {
    public static let twoRowThreshold = 6

    public let count: Int
    public let rows: Int
    public let columns: Int
    /// Columns shown at once; fewer than `columns` when the available width is too narrow.
    public let visibleColumns: Int
    public let tileWidth: Double
    public let spacing: Double

    public init(count: Int, availableWidth: Double, tileWidth: Double, spacing: Double) {
        let n = max(0, count)
        self.count = n
        rows = n >= Self.twoRowThreshold ? 2 : 1
        columns = n == 0 ? 0 : (n + rows - 1) / rows
        self.tileWidth = tileWidth
        self.spacing = spacing
        let fitting = availableWidth.isFinite ? Int(((availableWidth + spacing) / (tileWidth + spacing)).rounded(.down)) : columns
        visibleColumns = min(columns, max(1, fitting))
    }

    public var scrolls: Bool { columns > visibleColumns }

    /// Width of the visible part of the grid.
    public var visibleWidth: Double {
        visibleColumns == 0 ? 0 : Double(visibleColumns) * tileWidth + Double(visibleColumns - 1) * spacing
    }

    /// Window indices of column `column`, top to bottom.
    public func indices(inColumn column: Int) -> [Int] {
        guard column >= 0, column < columns else { return [] }
        return (column * rows..<min(count, column * rows + rows)).map { $0 }
    }
}
