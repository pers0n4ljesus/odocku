import Testing
@testable import OdockuCore

struct PreviewPanelLayoutTests {
    private func place(
        slot: (x: Double, y: Double), panel: (width: Double, height: Double) = (400, 300),
        screen: (width: Double, height: Double) = (1440, 900), ring: (x: Double, y: Double) = (720, 450)
    ) -> PreviewPanelLayout.Placement {
        PreviewPanelLayout.place(
            screen: screen, ringCenter: ring, platterRadius: 280, slotCenter: slot, slotHalfExtent: 40,
            panel: panel, gap: 14, margin: 12, tailInset: 30)
    }

    @Test func prefersTheSlotsSide() {
        #expect(place(slot: (900, 450)).side == .trailing)
        #expect(place(slot: (540, 450)).side == .leading)
    }

    @Test func staysClearOfRingAndPoppedIcon() {
        let right = place(slot: (900, 450))
        #expect(right.x >= 720 + 280 + 14)
        let left = place(slot: (540, 450))
        #expect(left.x + left.width <= 720 - 280 - 14)
        // A popped icon sticking out past the platter pushes the panel further.
        let popped = PreviewPanelLayout.place(
            screen: (1440, 900), ringCenter: (720, 450), platterRadius: 280, slotCenter: (1000, 450),
            slotHalfExtent: 40, panel: (300, 200), gap: 14, margin: 12, tailInset: 30)
        #expect(popped.x >= 1040 + 14)
    }

    @Test func flipsWhenThereIsNoRoom() {
        let p = place(slot: (900, 450), screen: (1300, 900), ring: (500, 450))  // right room 1300-12-794 = 494 -> fits
        #expect(p.side == .trailing)
        let flipped = place(slot: (1000, 450), panel: (500, 300), screen: (1500, 900), ring: (900, 450))
        #expect(flipped.side == .leading)
        #expect(!flipped.isNarrowed)
    }

    @Test func narrowsOnTheRoomierSideWhenNeitherFits() {
        let p = place(slot: (800, 450), panel: (600, 300), screen: (1000, 900), ring: (500, 450))
        #expect(p.isNarrowed)
        #expect(p.width < 600)
        #expect(p.x >= 0 && p.x + p.width <= 1000 - 12 + 0.001)
    }

    @Test func clampsVerticallyIntoScreen() {
        let top = place(slot: (900, 20))
        #expect(top.y == 12)
        #expect(top.tailY == 30)  // clamped clear of the corner
        let bottom = place(slot: (900, 890))
        #expect(bottom.y + bottom.height == 900 - 12)
        #expect(bottom.tailY == bottom.height - 30)
    }

    @Test func tailFollowsTheSlotWhenThereIsRoom() {
        let p = place(slot: (900, 400))
        #expect(p.y == 250)
        #expect(p.tailY == 150)
    }

    @Test func nearEdgeFacesTheRing() {
        let right = place(slot: (900, 450))
        #expect(right.nearEdgeX == right.x)
        let left = place(slot: (540, 450))
        #expect(left.nearEdgeX == left.x + left.width)
    }
}
