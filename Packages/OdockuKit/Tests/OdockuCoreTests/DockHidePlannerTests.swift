import Testing
@testable import OdockuCore

struct DockHidePlannerTests {
    private let userLive = DockAutohide(autohide: true, delay: nil, timeModifier: nil)

    @Test func hideSavesLiveAndWritesHidden() {
        let plan = DockHidePlanner.hide(live: userLive, saved: nil)
        #expect(plan.saved == userLive)
        #expect(plan.write == .hidden)
        #expect(plan.restartDock)
    }

    @Test func hideWhileAlreadyHiddenSavesSanitizedAndSkipsWrite() {
        let plan = DockHidePlanner.hide(live: .hidden, saved: nil)
        #expect(plan.saved == DockAutohide(autohide: true, delay: nil, timeModifier: nil))
        #expect(plan.write == nil)
        #expect(!plan.restartDock)
    }

    @Test func hideKeepsExistingSavedNeverOverwrites() {
        let saved = DockAutohide(autohide: false, delay: 0.2, timeModifier: 0.5)
        let plan = DockHidePlanner.hide(live: userLive, saved: saved)
        #expect(plan.saved == saved)
        #expect(plan.write == .hidden)
        let again = DockHidePlanner.hide(live: .hidden, saved: saved)
        #expect(again.saved == saved)
        #expect(again.write == nil)
    }

    @Test func restoreWritesSavedAndClears() {
        let plan = DockHidePlanner.restore(live: .hidden, saved: userLive)
        #expect(plan.write == userLive)
        #expect(plan.write?.delay == nil && plan.write?.timeModifier == nil)
        #expect(plan.saved == nil)
        #expect(plan.restartDock)
    }

    @Test func restoreSanitizesHiddenLookingSaved() {
        let plan = DockHidePlanner.restore(live: .hidden, saved: .hidden)
        #expect(plan.write == DockAutohide(autohide: true, delay: nil, timeModifier: nil))
    }

    @Test func restoreSavedEqualToLiveSkipsWriteButClears() {
        let plan = DockHidePlanner.restore(live: userLive, saved: userLive)
        #expect(plan.write == nil)
        #expect(plan.saved == nil)
        #expect(!plan.restartDock)
    }

    @Test func restoreWithoutSavedRecoversHiddenLive() {
        let plan = DockHidePlanner.restore(live: .hidden, saved: nil)
        #expect(plan.write == DockAutohide(autohide: true, delay: nil, timeModifier: nil))
        #expect(plan.restartDock)
    }

    @Test func restoreWithoutSavedAndNotHiddenIsNoOp() {
        let plan = DockHidePlanner.restore(live: userLive, saved: nil)
        #expect(plan == DockHidePlan(write: nil, saved: nil))
    }

    @Test func hideThenRestoreRoundTripsAndIsIdempotent() {
        let first = DockHidePlanner.hide(live: userLive, saved: nil)
        let second = DockHidePlanner.hide(live: .hidden, saved: first.saved)
        #expect(second.write == nil)
        #expect(second.saved == userLive)
        let restore = DockHidePlanner.restore(live: .hidden, saved: second.saved)
        #expect(restore.write == userLive)
        let again = DockHidePlanner.restore(live: userLive, saved: restore.saved)
        #expect(again == DockHidePlan(write: nil, saved: nil))
    }
}
