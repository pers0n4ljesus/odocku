import CoreGraphics
import Testing

@testable import OdockuCore

@Suite("RingCanvas")
struct RingCanvasTests {
    private let screen = CGSize(width: 1440, height: 900)

    @Test func initialIsTheRingSquarePlusMargin() {
        let rect = RingCanvas.initial(
            ringCenter: CGPoint(x: 700, y: 450), radius: 200, pointer: CGPoint(x: 700, y: 450), margin: 40,
            screen: screen)
        #expect(rect == CGRect(x: 460, y: 210, width: 480, height: 480))
    }

    @Test func initialHoldsAPointerOutsideTheRing() {
        // Ring clamped away from the corner the pointer is in: the grow-from-pointer animation must stay visible.
        let rect = RingCanvas.initial(
            ringCenter: CGPoint(x: 300, y: 300), radius: 200, pointer: CGPoint(x: 20, y: 20), margin: 40, screen: screen
        )
        #expect(rect.contains(CGPoint(x: 20, y: 20)))
        #expect(rect.maxX == 540 && rect.maxY == 540)
    }

    @Test func initialNeverLeavesTheScreen() {
        let rect = RingCanvas.initial(
            ringCenter: CGPoint(x: 1400, y: 880), radius: 200, pointer: CGPoint(x: 1439, y: 899), margin: 40,
            screen: screen)
        #expect(rect.maxX == 1440 && rect.maxY == 900)
        #expect(rect.minX == 1160 && rect.minY == 640)
    }

    @Test func growsToHoldAPopoverWithPadding() {
        let start = CGRect(x: 460, y: 210, width: 480, height: 480)
        let grown = RingCanvas.grown(
            start, toInclude: CGRect(x: 960, y: 300, width: 300, height: 200), padding: 20, screen: screen)
        #expect(grown == CGRect(x: 460, y: 210, width: 820, height: 480))
    }

    @Test func neverShrinksAndClampsToScreen() {
        let start = CGRect(x: 100, y: 100, width: 400, height: 400)
        #expect(
            RingCanvas.grown(
                start, toInclude: CGRect(x: 200, y: 200, width: 10, height: 10), padding: 20, screen: screen) == start)
        let wide = RingCanvas.grown(
            start, toInclude: CGRect(x: 1300, y: 800, width: 400, height: 400), padding: 0, screen: screen)
        #expect(wide == CGRect(x: 100, y: 100, width: 1340, height: 800))
    }

    @Test func emptyRectChangesNothing() {
        let start = CGRect(x: 100, y: 100, width: 400, height: 400)
        #expect(RingCanvas.grown(start, toInclude: .null, padding: 20, screen: screen) == start)
    }

    @Test func screenFrameFlipsToAppKitCoordinates() {
        let canvas = CGRect(x: 100, y: 50, width: 300, height: 200)
        let frame = RingCanvas.screenFrame(of: canvas, on: CGRect(x: -1440, y: 0, width: 1440, height: 900))
        #expect(frame == CGRect(x: -1340, y: 650, width: 300, height: 200))
    }
}
