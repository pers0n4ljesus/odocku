import Foundation
import Testing

@testable import OdockuCore

@Suite struct RingDragTests {
    // 20 slots → 18° each; 4 pinned at 0, 18, 36, 54.
    private let step = 18.0
    private var placements: [RingPlacement] {
        RingLayout.place((0..<20).map { .item(id: "\($0)") }).prefix(4).map { $0 }
    }

    @Test func nearestSlot() {
        #expect(RingDrag.insertionIndex(angle: 0, pinnedPlacements: placements, step: step) == 0)
        #expect(RingDrag.insertionIndex(angle: 20, pinnedPlacements: placements, step: step) == 1)
        #expect(RingDrag.insertionIndex(angle: 50, pinnedPlacements: placements, step: step) == 3)
        #expect(RingDrag.insertionIndex(angle: 355, pinnedPlacements: placements, step: step) == 0)
    }

    @Test func pastTheLastSlotIsTheEnd() {
        #expect(RingDrag.insertionIndex(angle: 70, pinnedPlacements: placements, step: step) == 4)
        #expect(RingDrag.insertionIndex(angle: 200, pinnedPlacements: placements, step: step) == 4)
        #expect(RingDrag.insertionIndex(angle: 300, pinnedPlacements: placements, step: step) == 4)
    }

    @Test func gapsSpanSlotCentres() {
        #expect(RingDrag.insertionGap(angle: 355, pinnedPlacements: placements, step: step) == 0)
        #expect(RingDrag.insertionGap(angle: 0, pinnedPlacements: placements, step: step) == 1)
        #expect(RingDrag.insertionGap(angle: 17, pinnedPlacements: placements, step: step) == 1)
        #expect(RingDrag.insertionGap(angle: 40, pinnedPlacements: placements, step: step) == 3)
        #expect(RingDrag.insertionGap(angle: 60, pinnedPlacements: placements, step: step) == 4)  // after the last
    }

    @Test func noGapBeyondTheLastCell() {
        #expect(RingDrag.insertionGap(angle: 80, pinnedPlacements: placements, step: step) == nil)
        #expect(RingDrag.insertionGap(angle: 200, pinnedPlacements: placements, step: step) == nil)
        #expect(RingDrag.insertionGap(angle: 320, pinnedPlacements: placements, step: step) == nil)
        #expect(RingDrag.insertionGap(angle: 10, pinnedPlacements: [], step: step) == nil)
    }

    @Test func emptyRun() {
        #expect(RingDrag.insertionIndex(angle: 10, pinnedPlacements: [], step: step) == 0)
    }

    @Test func movingForwardShiftsBetweenBack() {
        let o = RingDrag.offsets(total: 6, pinnedCount: 4, from: 1, target: 3, step: step)
        #expect(o == [0, 0, -step, -step, 0, 0])
    }

    @Test func movingBackShiftsBetweenForward() {
        let o = RingDrag.offsets(total: 6, pinnedCount: 4, from: 3, target: 1, step: step)
        #expect(o == [0, step, step, 0, 0, 0])
    }

    @Test func staysPutWhenTargetIsOrigin() {
        #expect(RingDrag.offsets(total: 5, pinnedCount: 4, from: 2, target: 2, step: step) == [0, 0, 0, 0, 0])
    }

    @Test func insertOpensAGapAtTarget() {
        let o = RingDrag.offsets(total: 6, pinnedCount: 4, from: nil, target: 2, step: step)
        #expect(o == [-9, -9, 9, 9, 0, 0])
    }

    @Test func zonesAndAngle() {
        let g = RingGeometry(units: 20, slotSize: 48, hasInnerRing: true)
        let c = g.center
        #expect(RingDrag.zone(of: c, geometry: g) == .inside)
        #expect(RingDrag.zone(of: (c.x, c.y - g.trackRadius), geometry: g) == .band)
        #expect(RingDrag.zone(of: (c.x, c.y - g.platterRadius - 5), geometry: g) == .outside)
        #expect(abs(RingDrag.angle(of: (c.x + 10, c.y), geometry: g) - 90) < 1e-9)
        #expect(abs(RingDrag.angle(of: (c.x, c.y - 10), geometry: g)) < 1e-9)
        #expect(abs(RingDrag.angle(of: (c.x - 10, c.y), geometry: g) - 270) < 1e-9)
    }
}
