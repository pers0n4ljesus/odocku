import Foundation
import Testing

@testable import OdockuCore

struct ShortcutGestureTests {
    @Test func toggleOpensThenCloses() {
        var g = ShortcutGesture()
        #expect(g.press(behaviour: .toggle, ringOpen: false, at: 0) == .open)
        #expect(g.release(at: 1) == .none)
        #expect(g.press(behaviour: .toggle, ringOpen: true, at: 2) == .close)
        #expect(g.release(at: 2.5) == .none)
    }

    @Test func holdLongPressCommits() {
        var g = ShortcutGesture()
        #expect(g.press(behaviour: .holdToPeek, ringOpen: false, at: 0) == .open)
        #expect(g.release(at: 0.8) == .commit)
    }

    @Test func holdQuickTapLeavesRingOpen() {
        var g = ShortcutGesture()
        #expect(g.press(behaviour: .holdToPeek, ringOpen: false, at: 0) == .open)
        #expect(g.release(at: 0.1) == .none)
    }

    @Test func holdPressWhileOpenCloses() {
        var g = ShortcutGesture()
        #expect(g.press(behaviour: .holdToPeek, ringOpen: true, at: 0) == .close)
        #expect(g.release(at: 2) == .none)
    }

    @Test func repeatPressWhileHeldAndOpenIsIgnored() {
        var g = ShortcutGesture()
        #expect(g.press(behaviour: .holdToPeek, ringOpen: false, at: 0) == .open)
        #expect(g.press(behaviour: .holdToPeek, ringOpen: true, at: 0.1) == .none)
        #expect(g.release(at: 1) == .commit)
    }

    @Test func pressWhileHeldButRingClosedOpens() {
        var g = ShortcutGesture()
        _ = g.press(behaviour: .holdToPeek, ringOpen: false, at: 0)
        #expect(g.press(behaviour: .holdToPeek, ringOpen: false, at: 1) == .open)
    }

    @Test func releaseWithoutPressIsNone() {
        var g = ShortcutGesture()
        #expect(g.release(at: 1) == .none)
    }

    @Test func behaviourCapturedAtPress() {
        var g = ShortcutGesture()
        _ = g.press(behaviour: .toggle, ringOpen: false, at: 0)
        #expect(g.release(at: 5) == .none)
        _ = g.press(behaviour: .holdToPeek, ringOpen: false, at: 10)
        #expect(g.release(at: 11) == .commit)
    }

    @Test func resetClearsHold() {
        var g = ShortcutGesture()
        _ = g.press(behaviour: .holdToPeek, ringOpen: false, at: 0)
        g.reset()
        #expect(g.release(at: 5) == .none)
    }
}
