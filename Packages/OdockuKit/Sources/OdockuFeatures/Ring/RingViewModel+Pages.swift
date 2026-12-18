import CoreGraphics
import Foundation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Ring full: a second concentric ring or pages (`RingOverflow`), and where slots sit on them.
extension RingViewModel {
    var pageCount: Int { overflow.pageCount }
    var hasPages: Bool { pageCount > 1 }
    /// Pages swap the first ring's apps too; with a second ring only the second ring changes.
    var firstRingContentID: Int { overflow.kind == .pages ? page : 0 }

    /// Lays out the first (and second) ring for the current page.
    func layOutRings(slotSize: Double) {
        let hasInner = !model.innerEntries.isEmpty
        let innerCount = model.innerEntries.count
        let first = overflow.firstRingEntries(page: page, all: model.outerEntries)
        secondPlacements = []
        secondStep = 0
        switch overflow.kind {
        case .single:
            placements = RingLayout.place(first)
            geometry = RingGeometry(
                units: RingLayout.units(first), slotSize: slotSize, hasInnerRing: hasInner, innerCount: innerCount)
        case .pages:
            placements = RingLayout.place(first, totalUnits: Double(overflow.capacity))
            geometry = RingGeometry(
                units: Double(overflow.capacity), slotSize: slotSize, hasInnerRing: hasInner, innerCount: innerCount)
        case .secondRing:
            placements = RingLayout.place(first, totalUnits: Double(overflow.capacity))
            geometry = RingGeometry(
                units: Double(overflow.capacity), slotSize: slotSize, hasInnerRing: hasInner,
                outerTrackRadius: overflow.secondTrackRadius, innerCount: innerCount)
            let second = overflow.secondRingEntries(page: page)
            let units = max(RingLayout.units(second), Double(overflow.secondCapacity))
            secondPlacements = RingLayout.place(second, totalUnits: units)
            secondStep = units > 0 ? 360 / units : 0
        }
    }

    func resetPage() {
        page = 0
    }

    /// Shows page `target` (clamped). Hover clears so no preview is left on a slot that just left.
    func setPage(_ target: Int) {
        let clamped = overflow.clamped(page: target)
        guard clamped != page else { return }
        page = clamped
        hoveredID = nil
        layOutRings(slotSize: geometry.slotSize)
    }

    /// Item id under `point` (platter space) on either ring or the inner ring.
    func itemID(at point: (x: Double, y: Double)) -> String? {
        RingHitTest.itemID(
            at: point, geometry: geometry, outer: placements, inner: innerPlacements, second: secondPlacements,
            outerStep: geometry.stepAngle, secondStep: secondStep)
    }

    /// An app/outer slot's placement and the radius of the track it sits on.
    func outerSlot(id: String) -> (placement: RingPlacement, radius: Double)? {
        if let placement = placements.first(where: { $0.entry == .item(id: id) }) {
            return (placement, geometry.trackRadius)
        }
        if let radius = geometry.secondTrackRadius,
            let placement = secondPlacements.first(where: { $0.entry == .item(id: id) })
        {
            return (placement, radius)
        }
        return nil
    }
}

extension RingViewModel {
    /// Radius the screen clamp keeps clear around the ring: the platter, plus the page dots below it.
    var footprintRadius: Double {
        geometry.platterRadius + (hasPages ? GlassTokens.Ring.pageDotsReserve : 0)
    }
}
