import Testing

@testable import OdockuCore

@Suite("RingPageScroll")
struct RingPageScrollTests {
    @Test func oneFlickIsOnePage() {
        var s = RingPageScroll()
        #expect(s.feed(deltaY: -10, phase: .began, threshold: 30) == 0)
        #expect(s.feed(deltaY: -25, phase: .changed, threshold: 30) == 1)
        #expect(s.feed(deltaY: -80, phase: .changed, threshold: 30) == 0)
        #expect(s.feed(deltaY: -80, phase: .momentum, threshold: 30) == 0)
        #expect(s.feed(deltaY: 0, phase: .ended, threshold: 30) == 0)
        // A new touch can step again, upward this time.
        #expect(s.feed(deltaY: 40, phase: .began, threshold: 30) == -1)
    }

    @Test func smallScrollsAccumulate() {
        var s = RingPageScroll()
        #expect(s.feed(deltaY: 0, phase: .began, threshold: 30) == 0)
        #expect(s.feed(deltaY: -10, phase: .changed, threshold: 30) == 0)
        #expect(s.feed(deltaY: -10, phase: .changed, threshold: 30) == 0)
        #expect(s.feed(deltaY: -10, phase: .changed, threshold: 30) == 1)
    }

    @Test func momentumAloneNeverSteps() {
        var s = RingPageScroll()
        #expect(s.feed(deltaY: -500, phase: .momentum, threshold: 30) == 0)
    }

    @Test func wheelNotchesStepEach() {
        var s = RingPageScroll()
        #expect(s.feed(deltaY: -1, phase: .discrete, threshold: 30) == 1)
        #expect(s.feed(deltaY: -1, phase: .discrete, threshold: 30) == 1)
        #expect(s.feed(deltaY: 1, phase: .discrete, threshold: 30) == -1)
    }

    @Test func reversingResetsAccumulation() {
        var s = RingPageScroll()
        #expect(s.feed(deltaY: -20, phase: .changed, threshold: 30) == 0)
        #expect(s.feed(deltaY: 20, phase: .changed, threshold: 30) == 0)
        #expect(s.feed(deltaY: 20, phase: .changed, threshold: 30) == -1)
    }
}
