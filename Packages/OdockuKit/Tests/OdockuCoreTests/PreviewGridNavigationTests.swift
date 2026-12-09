import Testing
@testable import OdockuCore

struct PreviewGridNavigationTests {
    private func grid(_ count: Int) -> PreviewGrid {
        PreviewGrid(count: count, availableWidth: .infinity, tileWidth: 200, spacing: 12)
    }

    @Test func nothingSelectedPicksAnEnd() {
        #expect(grid(3).step(from: nil, .right) == 0)
        #expect(grid(3).step(from: nil, .down) == 0)
        #expect(grid(3).step(from: nil, .left) == 2)
        #expect(grid(3).step(from: nil, .up) == 2)
        #expect(grid(0).step(from: nil, .right) == nil)
    }

    @Test func singleRowStepsAndWraps() {
        let g = grid(3)
        #expect(g.step(from: 0, .right) == 1)
        #expect(g.step(from: 2, .right) == 0)
        #expect(g.step(from: 0, .left) == 2)
        #expect(g.step(from: 1, .up) == 1)
    }

    @Test func twoRowsMoveAlongTheRow() {
        let g = grid(8)  // columns: [0,1] [2,3] [4,5] [6,7]
        #expect(g.step(from: 0, .right) == 2)
        #expect(g.step(from: 3, .right) == 5)
        #expect(g.step(from: 6, .right) == 0)
        #expect(g.step(from: 7, .right) == 1)
        #expect(g.step(from: 1, .left) == 7)
        #expect(g.step(from: 0, .down) == 1)
        #expect(g.step(from: 5, .up) == 4)
    }

    @Test func shortLastColumn() {
        let g = grid(7)  // columns: [0,1] [2,3] [4,5] [6]
        #expect(g.step(from: 5, .right) == 6)
        #expect(g.step(from: 1, .left) == 6)
        #expect(g.step(from: 6, .down) == 6)
        #expect(g.step(from: 6, .right) == 0)
    }

    @Test func staleIndexRestarts() {
        #expect(grid(3).step(from: 9, .right) == 0)
    }
}
