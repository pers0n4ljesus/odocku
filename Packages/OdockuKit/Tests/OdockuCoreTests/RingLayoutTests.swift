import Testing

@testable import OdockuCore

@Suite("RingLayout")
struct RingLayoutTests {
    /// The hi-fi design: 12 pinned │ 2 recent ┊ Bin  → 16 units of 22.5°.
    @Test func matchesDesignDefaultRing() {
        let pinned = (0..<12).map { RingEntry.item(id: "p\($0)") }
        let entries =
            pinned + [.divider(span: 1), .item(id: "r0"), .item(id: "r1"), .divider(span: 0), .item(id: "bin")]
        let angles = RingLayout.place(entries).map(\.angle)

        #expect(Array(angles.prefix(12)) == (0..<12).map { Double($0) * 22.5 })
        #expect(angles[12] == 270)  // pinned/recent divider
        #expect(angles[13] == 292.5)
        #expect(angles[14] == 315)
        #expect(angles[15] == 326.25)  // zero-span divider between Maps and Bin
        #expect(angles[16] == 337.5)  // Bin is last
    }

    @Test func evenlySpacesItemsOnly() {
        let angles = RingLayout.place((0..<4).map { .item(id: "\($0)") }).map(\.angle)
        #expect(angles == [0, 90, 180, 270])
    }

    @Test func emptyInputGivesNoPlacements() {
        #expect(RingLayout.place([]).isEmpty)
        #expect(RingLayout.place([.divider(span: 0)]).isEmpty)
    }

    @Test func pointUsesYDownScreenSpace() {
        let top = RingPlacement(entry: .item(id: "a"), angle: 0)
        let right = RingPlacement(entry: .item(id: "b"), angle: 90)
        let p0 = RingLayout.point(for: top, radius: 240, center: (288, 288))
        let p1 = RingLayout.point(for: right, radius: 240, center: (288, 288))
        #expect(abs(p0.x - 288) < 1e-9 && abs(p0.y - 48) < 1e-9)  // Finder slot centre in the design
        #expect(abs(p1.x - 528) < 1e-9 && abs(p1.y - 288) < 1e-9)  // Calendar slot centre
    }

    @Test func startAngleWrapsAround() {
        let angles = RingLayout.place([.item(id: "a"), .item(id: "b")], startAngle: 270).map(\.angle)
        #expect(angles == [270, 90])
    }

    @Test func innerStartAngleIsSymmetric() {
        #expect(RingLayout.innerStartAngle(count: 0) == 0)
        #expect(RingLayout.innerStartAngle(count: 1) == 0)
        #expect(RingLayout.innerStartAngle(count: 2) == 270)
        #expect(RingLayout.innerStartAngle(count: 4) == 315)
        #expect(RingLayout.innerStartAngle(count: 5) == 0)
        #expect(RingLayout.innerStartAngle(count: 6) == 330)
    }

    @Test func fiveInnerItemsMirrorAboutVertical() {
        let entries = (0..<5).map { RingEntry.item(id: "\($0)") }
        let angles = RingLayout.place(entries, startAngle: RingLayout.innerStartAngle(count: 5)).map(\.angle)
        #expect(angles == [0, 72, 144, 216, 288])
    }
}
