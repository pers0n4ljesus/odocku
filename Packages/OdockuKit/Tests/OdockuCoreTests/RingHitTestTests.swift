import Testing

@testable import OdockuCore

@Suite("RingHitTest")
struct RingHitTestTests {
    private let outer = RingLayout.place((0..<8).map { .item(id: "o\($0)") } + [.divider(span: 0.5)])
    private let inner = RingLayout.place([.item(id: "i0"), .item(id: "i1")], startAngle: 90)
    private var g: RingGeometry {
        RingGeometry(units: RingLayout.units(outer.map(\.entry)), slotSize: 48, hasInnerRing: true)
    }

    private func hit(_ p: (x: Double, y: Double)) -> String? {
        RingHitTest.itemID(at: p, geometry: g, outer: outer, inner: inner)
    }

    private func centre(of placement: RingPlacement, radius: Double) -> (x: Double, y: Double) {
        RingLayout.point(for: placement, radius: radius, center: g.center)
    }

    @Test func slotCentresHitTheirItem() {
        #expect(hit(centre(of: outer[0], radius: g.trackRadius)) == "o0")
        #expect(hit(centre(of: outer[3], radius: g.trackRadius)) == "o3")
        #expect(hit(centre(of: inner[1], radius: g.innerItemRadius)) == "i1")
    }

    @Test func pointBetweenNeighboursPicksTheNearer() {
        let a = centre(of: outer[1], radius: g.trackRadius)
        let b = centre(of: outer[2], radius: g.trackRadius)
        #expect(hit((a.x * 0.6 + b.x * 0.4, a.y * 0.6 + b.y * 0.4)) == "o1")
    }

    @Test func hubDividerAndOutsideMiss() {
        #expect(hit(g.center) == nil)
        #expect(hit(centre(of: outer[8], radius: g.trackRadius)) == nil)  // the divider's own spot
        #expect(hit((g.center.x, g.center.y - g.platterRadius - 40)) == nil)
    }

    @Test func emptyRingMisses() {
        #expect(RingHitTest.itemID(at: (0, 0), geometry: g, outer: [], inner: []) == nil)
    }
}
