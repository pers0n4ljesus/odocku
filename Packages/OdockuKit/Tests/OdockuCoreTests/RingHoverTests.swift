import Testing

@testable import OdockuCore

@Suite("RingHover")
struct RingHoverTests {
    private func items(_ n: Int) -> [RingPlacement] {
        RingLayout.place((0..<n).map { .item(id: "\($0)") })
    }

    @Test func noHoverMeansNoOffsets() {
        let p = items(8)
        #expect(RingHover.offsets(for: p, hoveredIndex: nil, step: 45, push: 5) == Array(repeating: 0, count: 8))
        #expect(RingHover.offsets(for: p, hoveredIndex: 99, step: 45, push: 5).allSatisfy { $0 == 0 })
    }

    @Test func neighboursPushedAwayAndEaseOut() {
        // 16 items, 22.5° steps; hover index 4 (90°).
        let o = RingHover.offsets(for: items(16), hoveredIndex: 4, step: 22.5, push: 6)
        #expect(o[4] == 0)
        #expect(o[5] == 6 && o[3] == -6)  // immediate neighbours: full push, away from the hovered slot
        #expect(abs(o[6] - 3) < 1e-9 && abs(o[2] + 3) < 1e-9)  // halfway through a 2-step fade
        #expect(o[7] == 0 && o[1] == 0)  // fade has ended
        #expect(o[12] == 0)  // opposite side never moves
    }

    @Test func wrapsAcrossTwelveOClock() {
        let o = RingHover.offsets(for: items(16), hoveredIndex: 0, step: 22.5, push: 6)
        #expect(o[1] == 6)
        #expect(o[15] == -6)  // 337.5° is the counter-clockwise neighbour
    }

    @Test func zeroSpanDividerMovesWithItsSide() {
        let p = RingLayout.place([.item(id: "a"), .item(id: "b"), .divider(span: 0), .item(id: "c"), .item(id: "d")])
        let o = RingHover.offsets(for: p, hoveredIndex: 1, step: 90, push: 10)
        #expect(o[2] == 10 && o[3] == 10)  // divider and the item past it slide together
        #expect(o[0] == -10)
    }

    @Test func offsetsNeverReorderEntries() {
        let p = items(12)
        let step = 30.0
        let o = RingHover.offsets(for: p, hoveredIndex: 3, step: step, push: 500)  // absurd push gets capped
        // Relative to the hovered slot, sorted by resting position; the moved angles must stay sorted.
        let origin = p[3].angle
        let pairs = zip(p, o).map { (RingHover.signedDelta(from: origin, to: $0.angle), $1) }.sorted { $0.0 < $1.0 }
        let moved = pairs.map { $0.0 + $0.1 }
        #expect(moved == moved.sorted())
    }

    @Test func twoItemRingLeavesTheOppositeAlone() {
        let o = RingHover.offsets(for: items(2), hoveredIndex: 0, step: 180, push: 10)
        #expect(o == [0, 0])
    }

    @Test func geometryConvertsArcToDegrees() {
        let g = RingGeometry(units: 16, slotSize: 48, hasInnerRing: true)
        #expect(g.stepAngle == 22.5)
        #expect(abs(g.angle(forArc: 2 * .pi * g.trackRadius) - 360) < 1e-9)
    }
}
