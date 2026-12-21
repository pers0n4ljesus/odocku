import Foundation

/// Tile arrangement of the window preview panel: one row up to 5 windows, two rows from 6 (DESIGN Interactions 6).
/// Tiles fill column by column, so a 2-row grid scrolls horizontally in reading-friendly pairs.
public struct PreviewGrid: Equatable, Sendable {
    public static let twoRowThreshold = 6

    public let count: Int
    public let rows: Int
    public let columns: Int
    /// Width of each column (max fitted tile width among its rows), so square/tall windows sit neatly spaced.
    public let columnWidths: [Double]
    /// Columns shown at once; fewer than `columns` when the available width is too narrow.
    public let visibleColumns: Int
    public let spacing: Double

    public init(count: Int, availableWidth: Double, tileWidth: Double, spacing: Double) {
        self.init(
            tileWidths: Array(repeating: tileWidth, count: max(0, count)),
            availableWidth: availableWidth,
            spacing: spacing
        )
    }

    public init(tileWidths: [Double], availableWidth: Double, spacing: Double) {
        let n = tileWidths.count
        self.count = n
        self.rows = n >= Self.twoRowThreshold ? 2 : 1
        let columnCount = n == 0 ? 0 : (n + rows - 1) / rows
        self.columns = columnCount
        self.spacing = spacing

        var widths: [Double] = []
        widths.reserveCapacity(columnCount)
        for column in 0..<columnCount {
            let start = column * rows
            let end = min(n, start + rows)
            widths.append(tileWidths[start..<end].max() ?? 0)
        }
        self.columnWidths = widths

        if columnCount == 0 {
            self.visibleColumns = 0
        } else if !availableWidth.isFinite {
            self.visibleColumns = columnCount
        } else {
            var fitting = 1
            var running = widths[0]
            while fitting < columnCount {
                let next = running + spacing + widths[fitting]
                if next <= availableWidth {
                    running = next
                    fitting += 1
                } else {
                    break
                }
            }
            self.visibleColumns = fitting
        }
    }

    public var scrolls: Bool { columns > visibleColumns }

    /// Width of column `column` (0 when out of bounds).
    public func width(ofColumn column: Int) -> Double {
        guard column >= 0, column < columnWidths.count else { return 0 }
        return columnWidths[column]
    }

    /// Width of the visible part of the grid.
    public var visibleWidth: Double {
        guard visibleColumns > 0 else { return 0 }
        let sum = columnWidths.prefix(visibleColumns).reduce(0, +)
        return sum + Double(visibleColumns - 1) * spacing
    }

    /// Window indices of column `column`, top to bottom.
    public func indices(inColumn column: Int) -> [Int] {
        guard column >= 0, column < columns else { return [] }
        return (column * rows..<min(count, column * rows + rows)).map { $0 }
    }
}
