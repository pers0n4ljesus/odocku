import Testing

@testable import OdockuCore

struct PreviewGridTests {
    private func grid(_ n: Int, width: Double = 10_000) -> PreviewGrid {
        PreviewGrid(count: n, availableWidth: width, tileWidth: 200, spacing: 12)
    }

    @Test func oneRowUpToFive() {
        for n in [1, 3, 5] {
            let g = grid(n)
            #expect(g.rows == 1)
            #expect(g.columns == n)
            #expect(!g.scrolls)
        }
    }

    @Test func twoRowsFromSix() {
        #expect(grid(6).rows == 2 && grid(6).columns == 3)
        #expect(grid(7).rows == 2 && grid(7).columns == 4)
        #expect(grid(12).rows == 2 && grid(12).columns == 6)
    }

    @Test func columnMajorOrder() {
        let g = grid(7)
        #expect(g.indices(inColumn: 0) == [0, 1])
        #expect(g.indices(inColumn: 3) == [6])
        #expect(g.indices(inColumn: 4).isEmpty)
    }

    @Test func narrowWidthScrolls() {
        let g = grid(12, width: 700)  // (700+12)/212 = 3
        #expect(g.visibleColumns == 3)
        #expect(g.scrolls)
        #expect(g.visibleWidth == 3 * 200 + 2 * 12)
    }

    @Test func alwaysShowsAtLeastOneColumn() {
        let g = grid(4, width: 50)
        #expect(g.visibleColumns == 1)
        #expect(g.scrolls)
    }

    @Test func emptyGrid() {
        let g = grid(0)
        #expect(g.columns == 0 && g.visibleWidth == 0 && !g.scrolls)
    }

    @Test func variableWidthsTightenSquareFinderWindows() {
        let g = PreviewGrid(tileWidths: [125, 125, 125], availableWidth: 10_000, spacing: 12)
        #expect(g.rows == 1 && g.columns == 3 && !g.scrolls)
        #expect(g.columnWidths == [125, 125, 125])
        #expect(g.visibleWidth == 399)
    }

    @Test func variableWidthsUseColumnMaxAndScrollWhenNarrow() {
        // 6 windows → 2 rows, 3 columns: [max(125,200)=200, max(125,90)=125, max(180,100)=180]
        let g = PreviewGrid(tileWidths: [125, 200, 125, 90, 180, 100], availableWidth: 360, spacing: 12)
        #expect(g.rows == 2 && g.columns == 3)
        #expect(g.columnWidths == [200, 125, 180])
        #expect(g.visibleColumns == 2)  // 200 + 12 + 125 = 337 <= 360 < 529
        #expect(g.scrolls)
        #expect(g.visibleWidth == 337)
        #expect(g.width(ofColumn: 1) == 125)
    }
}
