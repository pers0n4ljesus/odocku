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
}
