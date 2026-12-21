import CoreGraphics
import OdockuCore
import OdockuDesign
import SwiftUI

/// Sizes of the preview block (thumbnail grid + count dots), derived from the grid. Content-fitted.
enum PreviewMetrics {
    private typealias P = GlassTokens.Preview

    /// Thumbnail size from the Thumbnail size setting (read when the ring opens).
    static func currentTile() -> CGSize {
        let width = ThumbnailSize.loadWidth()
        return CGSize(width: width, height: ThumbnailSize.height(forWidth: width))
    }

    static func thumbnailMaxPoints(_ tile: CGSize) -> (width: Double, height: Double) {
        (Double(tile.width), Double(tile.height))
    }

    /// Fitted display width for `window`, preferring the captured image's exact aspect ratio.
    static func tileWidth(for window: WindowInfo, image: CGImage?, tile: CGSize) -> Double {
        let maxPoints = thumbnailMaxPoints(tile)
        let sourceSize: (width: Double, height: Double)?
        if let image {
            sourceSize = (Double(image.width), Double(image.height))
        } else if window.frame.width > 0, window.frame.height > 0 {
            sourceSize = (window.frame.width, window.frame.height)
        } else {
            sourceSize = nil
        }
        return ThumbnailSizing.tileWidth(for: sourceSize, in: maxPoints)
    }

    static func grid(
        windows: [WindowInfo], thumbnails: [UInt32: CGImage], tile: CGSize, availableWidth: Double = .infinity
    ) -> PreviewGrid {
        let widths = windows.map { tileWidth(for: $0, image: thumbnails[$0.id], tile: tile) }
        return PreviewGrid(tileWidths: widths, availableWidth: availableWidth, spacing: P.tileSpacing)
    }

    static func grid(count: Int, tile: CGSize, availableWidth: Double = .infinity) -> PreviewGrid {
        PreviewGrid(count: count, availableWidth: availableWidth, tileWidth: tile.width, spacing: P.tileSpacing)
    }

    static func gridHeight(_ grid: PreviewGrid, tile: CGSize) -> CGFloat {
        let rows = CGFloat(grid.rows)
        return rows * tile.height + max(0, rows - 1) * P.tileSpacing
    }

    static func dotsWidth(windowCount: Int) -> CGFloat {
        let n = CGFloat(max(0, windowCount))
        return n * P.dotSize + max(0, n - 1) * P.dotSpacing
    }

    /// Count dots only mean something with two or more windows.
    static func showsDots(windowCount: Int) -> Bool { windowCount > 1 }

    /// Grid plus the row of count dots under it (when shown).
    static func panelSize(grid: PreviewGrid, tile: CGSize, windowCount: Int) -> (width: Double, height: Double) {
        let height = gridHeight(grid, tile: tile)
        guard showsDots(windowCount: windowCount) else { return (grid.visibleWidth, height) }
        let width = max(grid.visibleWidth, dotsWidth(windowCount: windowCount))
        return (width, height + P.dotsTopSpacing + P.dotSize)
    }

    /// Width left for the grid when the block is narrowed to `panelWidth`.
    static func gridWidth(forPanelWidth panelWidth: Double) -> Double { max(0, panelWidth) }
}
