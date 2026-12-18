import Testing

@testable import OdockuCore

struct MultiStackLayoutTests {
    private let screen = (width: 1728.0, height: 1117.0)
    private let ringCenter = (x: 864.0, y: 558.0)
    private let platterRadius = 210.0
    private let gap = 18.0
    private let stackGap = 12.0
    private let margin = 12.0

    private func overlaps(_ a: PreviewPanelLayout.Placement, _ b: MultiStackLayout.OccupiedRect, gap: Double = 0)
        -> Bool
    {
        a.x < b.x + b.width + gap
            && a.x + a.width + gap > b.x
            && a.y < b.y + b.height + gap
            && a.y + a.height + gap > b.y
    }

    private func occupied(_ p: PreviewPanelLayout.Placement) -> MultiStackLayout.OccupiedRect {
        MultiStackLayout.OccupiedRect(x: p.x, y: p.y, width: p.width, height: p.height, side: p.side)
    }

    @Test func singleStackDelegatesToPreviewPanelLayout() {
        let slot = (x: 940.0, y: 520.0)
        let panel = (width: 392.0, height: 320.0)
        let multi = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: slot,
            slotHalfExtent: 28, panel: panel, existing: [], gap: gap, stackGap: stackGap, margin: margin)
        let single = PreviewPanelLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: slot,
            slotHalfExtent: 28, panel: panel, gap: gap, margin: margin)
        #expect(multi == single)
    }

    @Test func secondStackPlacesOnOppositeSideWithZeroOverlap() {
        let panel = (width: 392.0, height: 320.0)
        let first = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: (940, 520),
            slotHalfExtent: 28, panel: panel, existing: [], gap: gap, stackGap: stackGap, margin: margin)
        #expect(first.side == .trailing)

        // Even if the 2nd folder slot is also on the trailing half of the ring, it opens on the opposite side.
        let second = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: (950, 580),
            slotHalfExtent: 28, panel: panel, existing: [occupied(first)], gap: gap, stackGap: stackGap, margin: margin)
        #expect(second.side == .leading)
        #expect(!overlaps(second, occupied(first)))
        #expect(second.x >= margin)
        #expect(second.x + second.width <= ringCenter.x - platterRadius - gap + 0.001)
    }

    @Test func thirdAndFourthStacksTileVerticallyWithoutOverlap() {
        let panel = (width: 392.0, height: 300.0)
        let first = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: (940, 558),
            slotHalfExtent: 28, panel: panel, existing: [], gap: gap, stackGap: stackGap, margin: margin)
        let second = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: (780, 558),
            slotHalfExtent: 28, panel: panel, existing: [occupied(first)], gap: gap, stackGap: stackGap, margin: margin)
        let third = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: (940, 620),
            slotHalfExtent: 28, panel: panel, existing: [occupied(first), occupied(second)],
            gap: gap, stackGap: stackGap, margin: margin)
        let fourth = MultiStackLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: (780, 620),
            slotHalfExtent: 28, panel: panel, existing: [occupied(first), occupied(second), occupied(third)],
            gap: gap, stackGap: stackGap, margin: margin)

        #expect(first.side == .trailing)
        #expect(second.side == .leading)
        #expect(third.side == .trailing)
        #expect(fourth.side == .leading)

        let all = [first, second, third, fourth]
        for i in all.indices {
            #expect(all[i].y >= margin)
            #expect(all[i].y + all[i].height <= screen.height - margin)
            for j in (i + 1)..<all.count {
                #expect(!overlaps(all[i], occupied(all[j]), gap: stackGap - 0.001))
            }
        }
    }

    @Test func tilesOnAvailableSideWhenOppositeSideDoesNotFit() {
        let ringNearLeft = (x: 240.0, y: 500.0)
        let panel = (width: 380.0, height: 280.0)
        let first = MultiStackLayout.place(
            screen: screen, ringCenter: ringNearLeft, platterRadius: platterRadius, slotCenter: (300, 500),
            slotHalfExtent: 28, panel: panel, existing: [], gap: gap, stackGap: stackGap, margin: margin)
        let second = MultiStackLayout.place(
            screen: screen, ringCenter: ringNearLeft, platterRadius: platterRadius, slotCenter: (180, 500),
            slotHalfExtent: 28, panel: panel, existing: [occupied(first)], gap: gap, stackGap: stackGap, margin: margin)
        #expect(first.side == .trailing)
        #expect(second.side == .trailing)
        #expect(!overlaps(second, occupied(first), gap: stackGap - 0.001))
        #expect(second.y >= margin)
        #expect(second.y + second.height <= screen.height - margin)
    }

    @Test func smallScreenFallbackClampsInsideScreenBounds() {
        let smallScreen = (width: 1024.0, height: 640.0)
        let center = (x: 512.0, y: 320.0)
        let panel = (width: 392.0, height: 420.0)
        let existing = [
            MultiStackLayout.OccupiedRect(x: 740, y: 110, width: 272, height: 420, side: .trailing),
            MultiStackLayout.OccupiedRect(x: 12, y: 110, width: 272, height: 420, side: .leading),
        ]
        let placed = MultiStackLayout.place(
            screen: smallScreen, ringCenter: center, platterRadius: platterRadius, slotCenter: (580, 320),
            slotHalfExtent: 28, panel: panel, existing: existing, gap: gap, stackGap: stackGap, margin: margin)
        #expect(placed.x >= margin)
        #expect(placed.x + placed.width <= smallScreen.width - margin + 0.001)
        #expect(placed.y >= margin)
        #expect(placed.y + placed.height <= smallScreen.height - margin + 0.001)
    }

    @Test func narrowScreenPlacesSecondStackOnEmptyOppositeSide() {
        let narrowScreen = (width: 1100.0, height: 800.0)
        let center = (x: 550.0, y: 400.0)
        let panel = (width: 392.0, height: 320.0)
        let first = MultiStackLayout.place(
            screen: narrowScreen, ringCenter: center, platterRadius: platterRadius, slotCenter: (620, 400),
            slotHalfExtent: 28, panel: panel, existing: [], gap: gap, stackGap: stackGap, margin: margin)
        let second = MultiStackLayout.place(
            screen: narrowScreen, ringCenter: center, platterRadius: platterRadius, slotCenter: (620, 440),
            slotHalfExtent: 28, panel: panel, existing: [occupied(first)], gap: gap, stackGap: stackGap, margin: margin)
        #expect(second.side != first.side)
        #expect(second.isNarrowed)
        #expect(!overlaps(second, occupied(first)))
        #expect(second.x >= margin)
        #expect(second.x + second.width <= narrowScreen.width - margin + 0.001)
    }

    @Test func anchoredPreservesSideAndTopYAndClampsToScreen() {
        let trailingExisting = PreviewPanelLayout.Placement(
            x: ringCenter.x + platterRadius + gap, y: 200, width: 392, height: 220, side: .trailing, isNarrowed: false)
        let grownTrailing = MultiStackLayout.anchored(
            existingPlacement: trailingExisting, screen: screen, ringCenter: ringCenter, platterRadius: platterRadius,
            newPanel: (304, 380), gap: gap, margin: margin)
        #expect(grownTrailing.side == .trailing)
        #expect(grownTrailing.x == ringCenter.x + platterRadius + gap)
        #expect(grownTrailing.y == 200)
        #expect(grownTrailing.width == 304)
        #expect(grownTrailing.height == 380)

        let leadingExisting = PreviewPanelLayout.Placement(
            x: ringCenter.x - platterRadius - gap - 392, y: 900, width: 392, height: 200, side: .leading,
            isNarrowed: false)
        let grownLeading = MultiStackLayout.anchored(
            existingPlacement: leadingExisting, screen: screen, ringCenter: ringCenter, platterRadius: platterRadius,
            newPanel: (304, 380), gap: gap, margin: margin)
        #expect(grownLeading.side == .leading)
        #expect(grownLeading.nearEdgeX == ringCenter.x - platterRadius - gap)
        #expect(grownLeading.y == screen.height - margin - 380)
        #expect(grownLeading.y + grownLeading.height <= screen.height - margin)
    }
}
