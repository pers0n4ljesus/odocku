import CoreGraphics
import Testing

@testable import OdockuCore

@Suite("StackAim")
struct StackAimTests {
    private let panel = CGRect(x: 300, y: 100, width: 200, height: 300)

    private func heading(_ from: (Double, Double), _ to: (Double, Double), _ rect: CGRect? = nil) -> Bool {
        StackAim.isHeading(from: CGPoint(x: from.0, y: from.1), to: CGPoint(x: to.0, y: to.1), panel: rect ?? panel)
    }

    @Test func movingStraightTowardPanelIsHeading() {
        #expect(heading((100, 250), (150, 250)))
        #expect(heading((100, 250), (200, 180)))  // toward the upper part, inside the cone
    }

    @Test func movingAwayOrSidewaysIsNot() {
        #expect(!heading((100, 250), (50, 250)))
        #expect(!heading((100, 250), (100, 450)))
        #expect(!heading((100, 250), (100, 20)))
    }

    @Test func insidePanelIsAlwaysHeading() {
        #expect(heading((400, 200), (410, 210)))
        #expect(heading((100, 250), (400, 250)))
    }

    @Test func noMovementIsNot() {
        #expect(!heading((100, 250), (100, 250)))
    }

    @Test func panelOnTheLeft() {
        let left = CGRect(x: 0, y: 100, width: 100, height: 300)
        #expect(heading((400, 250), (350, 250), left))
        #expect(!heading((400, 250), (450, 250), left))
    }

    @Test func panelAboveAndBelow() {
        let above = CGRect(x: 100, y: 0, width: 300, height: 100)
        #expect(heading((250, 400), (250, 350), above))
        #expect(!heading((250, 400), (250, 450), above))
        let below = CGRect(x: 100, y: 500, width: 300, height: 100)
        #expect(heading((250, 200), (250, 250), below))
        #expect(!heading((250, 200), (250, 150), below))
        #expect(!heading((250, 200), (600, 200), below))
    }

    @Test func steepSidewaysDriftOutsideTheConeIsNot() {
        #expect(!heading((100, 250), (110, 600)))
    }
}
