import Testing

@testable import OdockuCore

@Suite("RingOverflow")
struct RingOverflowTests {
    private let slot = 48.0
    private let maxRadius = 300.0
    private let tail: [RingEntry] = [.divider(span: 0), .item(id: "bin")]

    private func apps(_ n: Int) -> [RingEntry] { (0..<n).map { .item(id: "a\($0)") } }

    private var capacity: Int { RingGeometry.capacity(maxPlatterRadius: maxRadius, slotSize: slot, hasInnerRing: true) }

    private func plan(_ apps: [RingEntry], mode: RingFullMode, maxRadius: Double? = 300) -> RingOverflow {
        RingOverflow.plan(
            appEntries: apps, tail: tail, mode: mode, slotSize: slot, hasInnerRing: true, maxPlatterRadius: maxRadius)
    }

    private func ids(_ entries: [RingEntry]) -> [String] {
        entries.compactMap { if case .item(let id) = $0 { id } else { nil } }
    }

    // MARK: Capacity
    @Test func capacityRoundTrips() {
        let n = capacity
        let fits = RingGeometry(units: Double(n), slotSize: slot, hasInnerRing: true)
        let over = RingGeometry(units: Double(n + 1), slotSize: slot, hasInnerRing: true)
        #expect(fits.platterRadius <= maxRadius)
        #expect(over.platterRadius > maxRadius)
    }

    @Test func capacityNeverBelowMinimumRing() {
        let tiny = RingGeometry.capacity(maxPlatterRadius: 10, slotSize: slot, hasInnerRing: true)
        let min = RingGeometry(units: 0, slotSize: slot, hasInnerRing: true).minTrackRadius
        #expect(tiny == RingGeometry.capacity(trackRadius: min, slotSize: slot))
    }

    // MARK: No overflow
    @Test func fittingRingIsSingle() {
        let a = apps(capacity - 2)  // + divider(0) + bin = capacity - 1 + ... fits
        let p = plan(a, mode: .pages)
        #expect(p.kind == .single)
        #expect(p.pageCount == 1)
        #expect(p.firstRingEntries(page: 0, all: a + tail) == a + tail)
    }

    @Test func exactFitIsSingleAndOneMoreOverflows() {
        let exact = apps(capacity - 1)  // + bin (the zero-span divider takes no units)
        #expect(plan(exact, mode: .pages).kind == .single)
        #expect(plan(apps(capacity), mode: .pages).kind == .pages)
        #expect(plan(apps(capacity), mode: .secondRing).kind == .secondRing)
    }

    @Test func noScreenMeansSingle() {
        #expect(plan(apps(500), mode: .pages, maxRadius: nil).kind == .single)
        #expect(plan(apps(500), mode: .secondRing, maxRadius: 0).kind == .single)
    }

    // MARK: Pages
    @Test func pagesKeepTailAndLoseNoApp() {
        let a = apps(capacity * 2)
        let p = plan(a, mode: .pages)
        #expect(p.kind == .pages)
        #expect(p.pageCount >= 3)
        var seen: [String] = []
        for page in 0..<p.pageCount {
            let entries = p.firstRingEntries(page: page, all: a + tail)
            #expect(Array(entries.suffix(2)) == tail)
            #expect(RingLayout.units(entries) <= Double(capacity))
            seen += ids(entries).filter { $0 != "bin" }
        }
        #expect(seen == ids(a))
    }

    @Test func pageIndexClamps() {
        let p = plan(apps(capacity * 2), mode: .pages)
        #expect(p.clamped(page: -3) == 0)
        #expect(p.clamped(page: 99) == p.pageCount - 1)
    }

    @Test func dividersNeverOrphaned() {
        var a = apps(capacity - 3)
        a.append(.divider(span: 0.5))
        a += apps(capacity).map { _ in RingEntry.item(id: "r") }
        let p = plan(a, mode: .pages)
        for chunk in p.chunks {
            if case .divider? = chunk.first { Issue.record("divider leads a chunk") }
            if case .divider? = chunk.last { Issue.record("divider trails a chunk") }
        }
    }

    @Test func dividerInsideChunkIsKept() {
        let a = apps(3) + [.divider(span: 0.5)] + apps(3).map { _ in RingEntry.item(id: "r") }
        let chunks = RingOverflow.fill(a, first: 10, rest: 10)
        #expect(chunks == [a])
    }

    @Test func dividerAtBoundaryIsDropped() {
        let a = apps(4) + [.divider(span: 0.5)] + [.item(id: "r0"), .item(id: "r1")]
        let chunks = RingOverflow.fill(a, first: 4, rest: 4)
        #expect(chunks == [apps(4), [.item(id: "r0"), .item(id: "r1")]])
    }

    // MARK: Second ring
    @Test func secondRingKeepsTailOnFirstRing() {
        let a = apps(capacity + 5)
        let p = plan(a, mode: .secondRing)
        #expect(p.kind == .secondRing)
        #expect(p.pageCount == 1)
        let first = p.firstRingEntries(page: 0, all: a + tail)
        let second = p.secondRingEntries(page: 0)
        #expect(Array(first.suffix(2)) == tail)
        #expect(!second.isEmpty)
        #expect(RingLayout.units(first) <= Double(p.capacity))
        #expect(ids(first).filter { $0 != "bin" } + ids(second) == ids(a))
        #expect(!second.contains(.item(id: "bin")))
    }

    @Test func secondRingGeometryFitsMax() {
        let p = plan(apps(capacity + 5), mode: .secondRing)
        let g = RingGeometry(
            units: Double(p.capacity), slotSize: slot, hasInnerRing: true, outerTrackRadius: p.secondTrackRadius)
        #expect(abs(g.platterRadius - maxRadius) < 1e-9)
        #expect(g.glassEdges.count == 5)
        #expect(g.glassEdges == g.glassEdges.sorted(by: >))
        #expect(g.firstBandOuterRadius < g.secondBandInnerRadius!)
        #expect(abs(g.secondBandInnerRadius! - g.firstBandOuterRadius - RingGeometry.bandGap) < 1e-9)
    }

    @Test func secondRingPagesWhenItOverflowsToo() {
        let a = apps(capacity * 3)
        let p = plan(a, mode: .secondRing)
        #expect(p.kind == .secondRing)
        #expect(p.pageCount >= 2)
        var seen = ids(p.firstApps)
        for page in 0..<p.pageCount {
            let second = p.secondRingEntries(page: page)
            #expect(RingLayout.units(second) <= Double(p.secondCapacity))
            seen += ids(second)
        }
        #expect(seen == ids(a))
        // The first ring is the same on every page.
        #expect(p.firstRingEntries(page: 0, all: []) == p.firstRingEntries(page: p.pageCount - 1, all: []))
    }

    @Test func tinyScreenFallsBackToPages() {
        let p = plan(apps(100), mode: .secondRing, maxRadius: 110)
        #expect(p.kind == .pages)
    }
}
