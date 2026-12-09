import Foundation
import Testing

@testable import OdockuCore

@Suite struct PinEditTests {
    private func app(_ id: String) -> AppItem { AppItem(id: id, name: id, url: nil, isRunning: false) }
    private func list(_ ids: String...) -> [AppItem] { ids.map(app) }
    private func ids(_ items: [AppItem]) -> [String] { items.map(\.id) }
    private let finder = "com.apple.finder"

    @Test func movesForwardAndBack() {
        let l = list(finder, "a", "b", "c")
        #expect(ids(PinEdit.moving("a", to: 3, in: l)) == [finder, "b", "c", "a"])
        #expect(ids(PinEdit.moving("c", to: 1, in: l)) == [finder, "c", "a", "b"])
    }

    @Test func nothingGoesBeforeFinder() {
        #expect(ids(PinEdit.moving("b", to: 0, in: list(finder, "a", "b"))) == [finder, "b", "a"])
        #expect(ids(PinEdit.inserting(app("n"), at: 0, in: list(finder, "a"))) == [finder, "n", "a"])
    }

    @Test func noFinderAllowsIndexZero() {
        #expect(ids(PinEdit.inserting(app("n"), at: 0, in: list("a"))) == ["n", "a"])
    }

    @Test func indexClampsToCount() {
        #expect(ids(PinEdit.inserting(app("n"), at: 99, in: list("a", "b"))) == ["a", "b", "n"])
        #expect(ids(PinEdit.moving("a", to: 99, in: list("a", "b"))) == ["b", "a"])
    }

    @Test func insertingPinnedMoves() {
        #expect(ids(PinEdit.inserting(app("a"), at: 1, in: list("a", "b", "c"))) == ["b", "a", "c"])
    }

    @Test func removing() {
        #expect(ids(PinEdit.removing("b", from: list("a", "b"))) == ["a"])
        #expect(ids(PinEdit.removing("zz", from: list("a"))) == ["a"])
    }

    @Test func finderIsFixed() {
        let l = list(finder, "a")
        #expect(PinEdit.removing(finder, from: l) == l)
        #expect(PinEdit.moving(finder, to: 1, in: l) == l)
        #expect(PinEdit.inserting(app(finder), at: 1, in: l) == l)
    }

    @Test func movingUnknownIsNoOp() {
        #expect(PinEdit.moving("x", to: 0, in: list("a")) == list("a"))
    }

    @Test func gapInsertKeepsOrder() {
        let l = list(finder, "a", "b")
        #expect(ids(PinEdit.inserting([app("x"), app("y")], atGap: 2, in: l)) == [finder, "a", "x", "y", "b"])
    }

    @Test func gapInsertOfPinnedBeforeGapUsesFinalIndex() {
        let l = list(finder, "a", "b", "c")
        #expect(ids(PinEdit.inserting([app("a")], atGap: 3, in: l)) == [finder, "b", "a", "c"])
        #expect(ids(PinEdit.inserting([app("a"), app("b")], atGap: 4, in: l)) == [finder, "c", "a", "b"])
        #expect(ids(PinEdit.inserting([app("c")], atGap: 1, in: l)) == [finder, "c", "a", "b"])
    }

    @Test func gapInsertIgnoresFinderAndClamps() {
        let l = list(finder, "a")
        #expect(ids(PinEdit.inserting([app(finder), app("n")], atGap: 0, in: l)) == [finder, "n", "a"])
        #expect(ids(PinEdit.inserting([app("n")], atGap: 99, in: l)) == [finder, "a", "n"])
    }
}
