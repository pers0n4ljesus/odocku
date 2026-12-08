import Foundation
import Testing

@testable import OdockuCore

struct RingPositionTests {
    // Left display has a negative origin; a third display sits above the main one.
    private let left = CGRect(x: -1000, y: 0, width: 1000, height: 800)
    private let main = CGRect(x: 0, y: 0, width: 1440, height: 900)
    private let above = CGRect(x: 0, y: 900, width: 1440, height: 900)

    @Test func insideEachFrame() {
        let frames = [left, main, above]
        #expect(RingPosition.screenIndex(for: CGPoint(x: -500, y: 400), in: frames) == 0)
        #expect(RingPosition.screenIndex(for: CGPoint(x: 500, y: 400), in: frames) == 1)
        #expect(RingPosition.screenIndex(for: CGPoint(x: 500, y: 1200), in: frames) == 2)
    }

    @Test func sharedEdgePicksAFrameContainingIt() {
        let i = RingPosition.screenIndex(for: CGPoint(x: 0, y: 400), in: [left, main])
        #expect(i == 0 || i == 1)
    }

    @Test func topEdgeMaxYIsInclusive() {
        let side = [CGRect(x: 0, y: 0, width: 100, height: 100), CGRect(x: 200, y: 0, width: 100, height: 100)]
        #expect(RingPosition.screenIndex(for: CGPoint(x: 250, y: 100), in: side) == 1)
        #expect(RingPosition.screenIndex(for: CGPoint(x: 100, y: 50), in: side) == 0)
    }

    @Test func outsideGoesToNearest() {
        #expect(RingPosition.screenIndex(for: CGPoint(x: 5000, y: 400), in: [left, main]) == 1)
        #expect(RingPosition.screenIndex(for: CGPoint(x: -3000, y: 400), in: [left, main]) == 0)
        #expect(RingPosition.screenIndex(for: CGPoint(x: 500, y: 5000), in: [main, above]) == 1)
    }

    @Test func emptyIsNil() { #expect(RingPosition.screenIndex(for: .zero, in: []) == nil) }

    private let usable = CGRect(x: 0, y: 0, width: 1000, height: 800)

    @Test func pointerInsideIsUnchanged() {
        let c = RingPosition.centre(anchor: .pointer, pointer: CGPoint(x: 500, y: 400), usable: usable, radius: 100)
        #expect(c == CGPoint(x: 500, y: 400))
    }

    @Test func pointerClampsAtEachEdge() {
        func c(_ x: Double, _ y: Double) -> CGPoint {
            RingPosition.centre(anchor: .pointer, pointer: CGPoint(x: x, y: y), usable: usable, radius: 100)
        }
        #expect(c(0, 400) == CGPoint(x: 100, y: 400))
        #expect(c(1000, 400) == CGPoint(x: 900, y: 400))
        #expect(c(500, 0) == CGPoint(x: 500, y: 100))
        #expect(c(500, 800) == CGPoint(x: 500, y: 700))
    }

    @Test func screenCentreIgnoresPointer() {
        let c = RingPosition.centre(anchor: .screenCentre, pointer: CGPoint(x: 5, y: 5), usable: usable, radius: 100)
        #expect(c == CGPoint(x: 500, y: 400))
    }

    @Test func tooSmallUsableUsesMid() {
        let tiny = CGRect(x: 0, y: 0, width: 100, height: 100)
        let c = RingPosition.centre(anchor: .pointer, pointer: CGPoint(x: 10, y: 90), usable: tiny, radius: 100)
        #expect(c == CGPoint(x: 50, y: 50))
    }
}
