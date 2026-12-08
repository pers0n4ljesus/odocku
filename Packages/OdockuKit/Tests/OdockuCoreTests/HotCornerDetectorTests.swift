import CoreGraphics
import Testing

@testable import OdockuCore

private func fire(_ d: inout HotCornerDetector, _ p: CGPoint, _ c: HotCorner, _ s: [CGRect]) -> Bool {
    d.update(pointer: p, corner: c, screens: s)
}

struct HotCornerDetectorTests {
    let screen = CGRect(x: 0, y: 0, width: 1000, height: 800)
    let away = CGPoint(x: 500, y: 400)

    /// Primes the detector with an away-from-corner first update.
    private func primed(_ screens: [CGRect]) -> HotCornerDetector {
        var d = HotCornerDetector()
        _ = d.update(pointer: away, corner: .topLeft, screens: screens)
        return d
    }

    @Test func eachCornerFiresOnSingleDisplay() {
        let points: [(HotCorner, CGPoint)] = [
            (.topLeft, CGPoint(x: 0, y: 800)), (.topRight, CGPoint(x: 1000, y: 800)),
            (.bottomLeft, CGPoint(x: 0, y: 0)), (.bottomRight, CGPoint(x: 1000, y: 0)),
        ]
        for (corner, p) in points {
            var d = HotCornerDetector()
            _ = d.update(pointer: away, corner: corner, screens: [screen])
            #expect(fire(&d, p, corner, [screen]), "\(corner)")
            var other = HotCornerDetector()
            let wrong = corner == .topLeft ? HotCorner.bottomRight : .topLeft
            _ = other.update(pointer: away, corner: wrong, screens: [screen])
            #expect(!fire(&other, p, wrong, [screen]))
        }
    }

    @Test func withinTriggerDistanceOnly() {
        var d = primed([screen])
        #expect(!fire(&d, CGPoint(x: 3, y: 797), .topLeft, [screen]))
        #expect(fire(&d, CGPoint(x: 2, y: 798), .topLeft, [screen]))
    }

    @Test func firesOnceThenNeedsRearm() {
        var d = primed([screen])
        let corner = CGPoint(x: 0, y: 800)
        #expect(fire(&d, corner, .topLeft, [screen]))
        #expect(!fire(&d, corner, .topLeft, [screen]))
        // Moves out a little (inside rearm distance) and back: still disarmed.
        #expect(!fire(&d, CGPoint(x: 30, y: 770), .topLeft, [screen]))
        #expect(!fire(&d, corner, .topLeft, [screen]))
        // Leaves beyond rearm distance, then arrives again.
        #expect(!fire(&d, away, .topLeft, [screen]))
        #expect(fire(&d, corner, .topLeft, [screen]))
    }

    @Test func startingInCornerDoesNotFire() {
        var d = HotCornerDetector()
        let corner = CGPoint(x: 0, y: 800)
        #expect(!fire(&d, corner, .topLeft, [screen]))
        #expect(!fire(&d, corner, .topLeft, [screen]))
        _ = d.update(pointer: away, corner: .topLeft, screens: [screen])
        #expect(fire(&d, corner, .topLeft, [screen]))
    }

    @Test func resetRestoresStartingBehaviour() {
        var d = primed([screen])
        #expect(fire(&d, CGPoint(x: 0, y: 800), .topLeft, [screen]))
        d.reset()
        #expect(!fire(&d, CGPoint(x: 0, y: 800), .topLeft, [screen]))
    }

    @Test func sideBySideSharedCornersNeverFire() {
        let left = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let right = CGRect(x: 1000, y: 0, width: 1000, height: 800)
        let screens = [left, right]
        // Inner corners (shared).
        for (corner, p) in [(HotCorner.topRight, CGPoint(x: 1000, y: 800)), (.bottomRight, CGPoint(x: 1000, y: 0))] {
            var d = primed(screens)
            _ = d.update(pointer: away, corner: corner, screens: screens)
            #expect(!fire(&d, p, corner, screens))
        }
        for (corner, p) in [(HotCorner.topLeft, CGPoint(x: 1000, y: 800)), (.bottomLeft, CGPoint(x: 1000, y: 0))] {
            var d = primed(screens)
            _ = d.update(pointer: CGPoint(x: 1500, y: 400), corner: corner, screens: screens)
            #expect(!fire(&d, p, corner, screens))
        }
        // Outer corners fire.
        var d = HotCornerDetector()
        _ = d.update(pointer: away, corner: .topLeft, screens: screens)
        #expect(fire(&d, CGPoint(x: 0, y: 800), .topLeft, screens))
        var r = HotCornerDetector()
        _ = r.update(pointer: away, corner: .bottomRight, screens: screens)
        #expect(fire(&r, CGPoint(x: 2000, y: 0), .bottomRight, screens))
    }

    @Test func partlySharedCornersFollowTheNudgeRule() {
        let a = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let b = CGRect(x: 1000, y: 200, width: 1000, height: 800)
        let screens = [a, b]
        func fires(_ corner: HotCorner, at p: CGPoint) -> Bool {
            var d = HotCornerDetector()
            _ = d.update(pointer: CGPoint(x: 500, y: 400), corner: corner, screens: screens)
            return fire(&d, p, corner, screens)
        }
        #expect(!fires(.topRight, at: CGPoint(x: 1000, y: 800)))  // A top-right: B lies diagonally outward
        #expect(fires(.bottomRight, at: CGPoint(x: 1000, y: 0)))  // A bottom-right: nothing outward
        #expect(!fires(.bottomLeft, at: CGPoint(x: 1000, y: 200)))  // B bottom-left: A lies diagonally outward
        #expect(fires(.topLeft, at: CGPoint(x: 1000, y: 1000)))  // B top-left: nothing outward
    }

    @Test func noneNeverFires() {
        var d = primed([screen])
        #expect(!fire(&d, CGPoint(x: 0, y: 800), .none, [screen]))
    }
}
