import Foundation
import Testing

@testable import OdockuCore

@Suite("Stacks")
struct StackTests {
    private func entry(
        _ name: String, isDirectory: Bool = false, added: Double? = nil, modified: Double? = nil
    ) -> StackEntry {
        StackEntry(
            url: URL(fileURLWithPath: "/x/\(name)"), name: name, isDirectory: isDirectory,
            dateAdded: added.map { Date(timeIntervalSince1970: $0) },
            dateModified: modified.map { Date(timeIntervalSince1970: $0) })
    }

    @Test func downloadsNewestFirstFallingBackToModified() {
        let sorted = StackSort.dateAdded.sorted([
            entry("old", added: 1), entry("modOnly", modified: 5), entry("new", added: 9), entry("none"),
        ])
        #expect(sorted.map(\.name) == ["new", "modOnly", "old", "none"])
    }

    @Test func nameOrderIsNumericAndIgnoresCase() {
        let sorted = StackSort.name.sorted([entry("file10"), entry("File2"), entry("apple")])
        #expect(sorted.map(\.name) == ["apple", "File2", "file10"])
    }

    @Test func nameOrderGroupsFoldersBeforeFiles() {
        let sorted = StackSort.name.sorted([
            entry("alpha.txt"),
            entry("Zeta", isDirectory: true),
            entry("beta.txt"),
            entry("Archive", isDirectory: true),
        ])
        #expect(sorted.map(\.name) == ["Archive", "Zeta", "alpha.txt", "beta.txt"])
    }

    @Test func policies() {
        #expect(StackSort.policy(for: .downloads) == .dateAdded)
        #expect(StackSort.policy(for: .downloads, isAtRoot: true) == .dateAdded)
        #expect(StackSort.policy(for: .downloads, isAtRoot: false) == .name)
        #expect(StackSort.policy(for: .documents) == .name)
        #expect(StackSort.policy(for: .applications) == .name)
    }

    @Test func styleDefaultsToFan() {
        let defaults = UserDefaults(suiteName: "StackTests-\(UUID())")!
        #expect(StackViewStyle.load(defaults: defaults) == .fan)
        defaults.set("nonsense", forKey: SettingsKey.stacksView)
        #expect(StackViewStyle.load(defaults: defaults) == .fan)
        defaults.set("grid", forKey: SettingsKey.stacksView)
        #expect(StackViewStyle.load(defaults: defaults) == .grid)
    }

    @Test func fanRisesAndBowsAwayFromTheRing() {
        let r = StackFanLayout.layout(count: 4, maxItems: 10, step: 50, bow: 2, side: .trailing)
        #expect(r.items.map(\.dy) == [0, -50, -100, -150])
        #expect(r.items.map(\.dx) == [0, 2, 8, 18])
        #expect(r.labelSide == .trailing)
        #expect(r.maxOffset == 18)
    }

    @Test func fanMirrorsOnTheLeadingSide() {
        let r = StackFanLayout.layout(count: 3, maxItems: 10, step: 50, bow: 2, side: .leading)
        #expect(r.items.map(\.dx) == [0, -2, -8])
        #expect(r.labelSide == .leading)
    }

    @Test func fanIsCappedAndHandlesEmpty() {
        #expect(StackFanLayout.layout(count: 30, maxItems: 10, step: 50, bow: 1, side: .trailing).items.count == 10)
        let empty = StackFanLayout.layout(count: 0, maxItems: 10, step: 50, bow: 1, side: .trailing)
        #expect(empty.items.isEmpty && empty.maxOffset == 0)
    }

    @Test func fanFittingLeavesRoomForTheChip() {
        #expect(StackFanLayout.fittingEntries(requested: 50, maxItems: 10, step: 50, availableHeight: 1000) == 9)
        #expect(StackFanLayout.fittingEntries(requested: 50, maxItems: 10, step: 50, availableHeight: 200) == 3)
        #expect(StackFanLayout.fittingEntries(requested: 2, maxItems: 10, step: 50, availableHeight: 1000) == 2)
        #expect(StackFanLayout.fittingEntries(requested: 5, maxItems: 10, step: 50, availableHeight: 10) == 0)
    }

    @Test func fanAnchorStaysOnScreen() {
        #expect(StackFanLayout.anchorY(slotY: 400, count: 3, step: 50, screenHeight: 800, margin: 10) == 400)
        // Too low: the first item sits just above the bottom margin.
        #expect(StackFanLayout.anchorY(slotY: 790, count: 3, step: 50, screenHeight: 800, margin: 10) == 765)
        // Too high: the top item sits just under the top margin.
        #expect(StackFanLayout.anchorY(slotY: 20, count: 3, step: 50, screenHeight: 800, margin: 10) == 135)
    }

    @Test func gridDimensions() {
        let g = StackGridLayout(count: 7, maxColumns: 4, maxVisibleRows: 4)
        #expect(g.columns == 4 && g.rows == 2 && g.visibleRows == 2 && !g.scrolls)
        let big = StackGridLayout(count: 40, maxColumns: 4, maxVisibleRows: 4)
        #expect(big.rows == 10 && big.visibleRows == 4 && big.scrolls)
        let few = StackGridLayout(count: 2, maxColumns: 4, maxVisibleRows: 4)
        #expect(few.columns == 2 && few.rows == 1)
        let empty = StackGridLayout(count: 0, maxColumns: 4, maxVisibleRows: 4)
        #expect(empty.columns == 0 && empty.rows == 0 && empty.visibleRows == 0 && !empty.scrolls)
    }

    @Test func columnsForWidthFitsWholeCells() {
        #expect(StackGridLayout.columns(forWidth: 368, cellWidth: 92) == 4)
        #expect(StackGridLayout.columns(forWidth: 459, cellWidth: 92) == 4)
        #expect(StackGridLayout.columns(forWidth: 460, cellWidth: 92) == 5)
        #expect(StackGridLayout.columns(forWidth: 50, cellWidth: 92) == 1)
    }

    @Test func resizedSizeClampsToMinAndMax() {
        let grown = StackGridLayout.resizedSize(
            current: (392, 402), delta: (100, 50), minSize: (304, 240), maxSize: (800, 700))
        #expect(grown == (492, 452))
        let shrunk = StackGridLayout.resizedSize(
            current: (392, 402), delta: (-200, -300), minSize: (304, 240), maxSize: (800, 700))
        #expect(shrunk == (304, 240))
        let capped = StackGridLayout.resizedSize(
            current: (392, 402), delta: (600, 500), minSize: (304, 240), maxSize: (800, 700))
        #expect(capped == (800, 700))
    }
}
