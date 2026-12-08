import Testing

@testable import OdockuCore

@Suite struct RingGeometryTests {
    @Test func minimumRadiusForFewItems() {
        let g = RingGeometry(units: 3, slotSize: 48, hasInnerRing: true)
        #expect(g.trackRadius == g.minTrackRadius)
        #expect(g.hubDiameter == 84)
        #expect(g.innerItemDiameter == 29)
    }

    @Test func growsLinearlyForManyItems() {
        let a = RingGeometry(units: 40, slotSize: 48, hasInnerRing: true)
        let b = RingGeometry(units: 80, slotSize: 48, hasInnerRing: true)
        #expect(a.trackRadius > a.minTrackRadius)
        #expect(abs(b.trackRadius - 2 * a.trackRadius) < 1e-9)
    }

    @Test func noInnerRingIsSmaller() {
        let with = RingGeometry(units: 5, slotSize: 48, hasInnerRing: true)
        let without = RingGeometry(units: 5, slotSize: 48, hasInnerRing: false)
        #expect(without.platterDiameter < with.platterDiameter)
    }

    @Test func itemsAtPitchFitCircumference() {
        let g = RingGeometry(units: 30, slotSize: 48, hasInnerRing: true)
        #expect(abs(2 * .pi * g.trackRadius - 30 * g.pitch) < 1e-9)
        #expect(g.pitch == 54)
    }

    @Test func scalesWithSlotSize() {
        let small = RingGeometry(units: 3, slotSize: 36, hasInnerRing: true)
        let big = RingGeometry(units: 3, slotSize: 72, hasInnerRing: true)
        #expect(abs(big.minTrackRadius / small.minTrackRadius - 2) < 0.05)
        #expect(RingGeometry(units: 1, slotSize: 5, hasInnerRing: false).slotSize == RingGeometry.minSlot)
    }

    @Test func dividersStraddleTrack() {
        let g = RingGeometry(units: 12, slotSize: 48, hasInnerRing: true)
        #expect(abs(g.dividerOuterRadius - g.dividerInnerRadius - 48 * 0.8) < 1e-9)
        #expect(g.dividerOuterRadius < g.platterRadius)
    }

    @Test func layoutUnitsCountsDividerSpans() {
        let e: [RingEntry] = [.item(id: "a"), .divider(span: 0.5), .item(id: "b"), .divider(span: 0)]
        #expect(RingLayout.units(e) == 2.5)
    }
}
