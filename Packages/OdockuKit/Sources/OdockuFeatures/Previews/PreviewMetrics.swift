import OdockuCore
import OdockuDesign
import SwiftUI

/// Sizes of the preview panel, derived from the grid. Content-fitted, like the ring.
enum PreviewMetrics {
    private typealias P = GlassTokens.Preview

    static var tileHeight: CGFloat { P.thumbnailHeight + P.titleSpacing + P.titleHeight }

    static func grid(count: Int, availableWidth: Double = .infinity) -> PreviewGrid {
        PreviewGrid(count: count, availableWidth: availableWidth, tileWidth: P.thumbnailWidth, spacing: P.tileSpacing)
    }

    static func gridHeight(_ grid: PreviewGrid) -> CGFloat {
        let rows = CGFloat(grid.rows)
        return rows * tileHeight + max(0, rows - 1) * P.tileSpacing
    }

    /// Panel size including the tail's length on the side facing the ring.
    static func panelSize(grid: PreviewGrid, hasFooter: Bool) -> (width: Double, height: Double) {
        let width = grid.visibleWidth + 2 * P.panelPadding + P.tailLength
        var height = 2 * P.panelPadding + P.headerHeight + P.headerSpacing + gridHeight(grid)
        if hasFooter { height += P.footerSpacing + P.footerHeight }
        return (width, height)
    }

    /// Width left for the grid when the panel is narrowed to `panelWidth`.
    static func gridWidth(forPanelWidth panelWidth: Double) -> Double {
        max(0, panelWidth - 2 * P.panelPadding - P.tailLength)
    }
}
