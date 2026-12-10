import Testing

@testable import OdockuCore

@Suite("RingModel")
struct RingModelTests {
    private func app(_ id: String, running: Bool = false) -> AppItem {
        AppItem(id: id, name: id, url: nil, isRunning: running)
    }
    private func apps(_ prefix: String, _ n: Int) -> [AppItem] { (0..<n).map { app("\(prefix)\($0)") } }
    private func ids(_ entries: [RingEntry]) -> [String] {
        entries.map {
            switch $0 {
            case .item(let id): id
            case .divider(let s): "|\(Int(s))"
            }
        }
    }

    @Test func matchesDesignDefaultRing() {
        let model = RingModel(pinned: apps("p", 12), recent: apps("r", 2), running: [])
        let expected: [RingEntry] =
            (0..<12).map { .item(id: "p\($0)") }
            + [.divider(span: 1), .item(id: "r0"), .item(id: "r1"), .divider(span: 0), .item(id: "bin")]
        #expect(model.outerEntries == expected)
        #expect(RingLayout.place(model.outerEntries).last?.angle == 337.5)
        #expect(model.innerEntries.count == 5)  // 4 Dock items + Settings
    }

    @Test func runningFlagsAreMerged() {
        let model = RingModel(pinned: [app("a"), app("b", running: true)], recent: [], running: [app("a")])
        #expect(model.pinned.map(\.isRunning) == [true, false])
    }

    @Test func pinnedIsDeduped() {
        let model = RingModel(pinned: [app("a"), app("b"), app("a")], recent: [], running: [])
        #expect(model.pinned.map(\.id) == ["a", "b"])
    }

    @Test func runningUnpinnedComeFirstAndIgnoreCap() {
        let running = [app("x"), app("y"), app("z"), app("w")]
        let model = RingModel(
            pinned: [app("p")], recent: [app("r0"), app("r1")], running: running + [app("p")],
            options: .init(recentLimit: 1))
        #expect(model.recent.map(\.id) == ["x", "y", "z", "w", "r0"])
        #expect(model.recent.prefix(4).allSatisfy { $0.isRunning })
        #expect(!model.recent[4].isRunning)
    }

    @Test func recentLimitCapsAndClamps() {
        let r = apps("r", 5)
        #expect(RingModel(pinned: [], recent: r, running: [], options: .init(recentLimit: 2)).recent.count == 2)
        #expect(RingModel(pinned: [], recent: r, running: [], options: .init(recentLimit: 0)).recent.isEmpty)
        #expect(RingModel(pinned: [], recent: r, running: [], options: .init(recentLimit: -4)).recent.isEmpty)
    }

    @Test func showRecentOffKeepsOnlyRunning() {
        let model = RingModel(
            pinned: [], recent: apps("r", 2), running: [app("x")], options: .init(showRecent: false))
        #expect(model.recent.map(\.id) == ["x"])
    }

    @Test func recentAlsoPinnedIsNotDuplicated() {
        let model = RingModel(pinned: [app("a")], recent: [app("a"), app("b")], running: [])
        #expect(model.recent.map(\.id) == ["b"])
        #expect(ids(model.outerEntries).filter { $0 == "a" }.count == 1)
    }

    @Test func emptyInputsGiveOnlyBin() {
        let model = RingModel(pinned: [], recent: [], running: [], options: .init(innerItems: []))
        #expect(model.outerEntries == [.item(id: "bin")])
        #expect(model.innerEntries.isEmpty)
    }

    @Test func noPinnedMeansNoLeadingDivider() {
        let model = RingModel(pinned: [], recent: [app("r")], running: [])
        #expect(ids(model.outerEntries) == ["r", "|0", "bin"])
    }

    @Test func innerRingOnUsesFixedOrder() {
        let model = RingModel(
            pinned: [], recent: [], running: [],
            options: .init(innerItems: [.minimisedWindows, .applications, .applications, .settings]))
        #expect(
            model.innerEntries == [
                .item(id: "inner.applications"), .item(id: "inner.minimisedWindows"), .item(id: "inner.settings"),
            ])
        #expect(model.outerEntries == [.item(id: "bin")])
    }

    @Test func innerRingOffAppendsBeforeBin() {
        let model = RingModel(
            pinned: [app("p")], recent: [app("r")], running: [], options: .init(showInnerRing: false))
        #expect(model.innerEntries.isEmpty)
        #expect(
            ids(model.outerEntries) == [
                "p", "|1", "r", "|1", "inner.applications", "inner.downloads", "inner.documents",
                "inner.minimisedWindows", "inner.settings", "bin",
            ])
    }

    @Test func innerRingOffWithNoInnerItemsKeepsBinDivider() {
        let model = RingModel(
            pinned: [app("p")], recent: [], running: [], options: .init(showInnerRing: false, innerItems: []))
        #expect(ids(model.outerEntries) == ["p", "|0", "bin"])
    }

    @Test func innerRingOffWithNoAppsHasNoLeadingDivider() {
        let model = RingModel(pinned: [], recent: [], running: [], options: .init(showInnerRing: false))
        #expect(
            ids(model.outerEntries) == [
                "inner.applications", "inner.downloads", "inner.documents", "inner.minimisedWindows",
                "inner.settings", "bin",
            ])
    }

    @Test func lookupFindsEveryKind() {
        let model = RingModel(pinned: [app("p")], recent: [app("r")], running: [])
        #expect(model.item(id: "p") == .app(app("p"), section: .pinned))
        #expect(model.item(id: "r") == .app(app("r"), section: .recent))
        #expect(model.item(id: "inner.downloads") == .inner(.downloads))
        #expect(model.item(id: "bin") == .bin)
        #expect(model.item(id: "nope") == nil)
    }
}
