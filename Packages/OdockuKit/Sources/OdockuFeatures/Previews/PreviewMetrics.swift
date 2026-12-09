import OdockuCore
import OdockuDesign
import SwiftUI

/// Sizes of the preview block (thumbnail grid + count dots), derived from the grid. Content-fitted.
enum PreviewMetrics {
    private typealias P = GlassTokens.Preview

    static var thumbnailMaxPoints: (width: Double, height: Double) {
        (Double(P.thumbnailWidth), Double(P.thumbnailHeight))
    }

    static func grid(count: Int, availableWidth: Double = .infinity) -> PreviewGrid {
        PreviewGrid(count: count, availableWidth: availableWidth, tileWidth: P.thumbnailWidth, spacing: P.tileSpacing)
    }

    static func gridHeight(_ grid: PreviewGrid) -> CGFloat {
        let rows = CGFloat(grid.rows)
        return rows * P.thumbnailHeight + max(0, rows - 1) * P.tileSpacing
    }

    static func dotsWidth(windowCount: Int) -> CGFloat {
        let n = CGFloat(max(0, windowCount))
        return n * P.dotSize + max(0, n - 1) * P.dotSpacing
    }

    /// Count dots only mean something with two or more windows.
    static func showsDots(windowCount: Int) -> Bool { windowCount > 1 }

    /// Grid plus the row of count dots under it (when shown).
    static func panelSize(grid: PreviewGrid, windowCount: Int) -> (width: Double, height: Double) {
        guard showsDots(windowCount: windowCount) else { return (grid.visibleWidth, gridHeight(grid)) }
        let width = max(grid.visibleWidth, dotsWidth(windowCount: windowCount))
        return (width, gridHeight(grid) + P.dotsTopSpacing + P.dotSize)
    }

    /// Width left for the grid when the block is narrowed to `panelWidth`.
    static func gridWidth(forPanelWidth panelWidth: Double) -> Double { max(0, panelWidth) }
}
