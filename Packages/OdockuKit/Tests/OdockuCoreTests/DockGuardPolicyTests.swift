import Testing
@testable import OdockuCore

struct DockGuardPolicyTests {
    @Test func startupWithoutOdockuRestoresAndExits() {
        #expect(DockGuardPolicy.decide(.startup(odockuRunning: false)) == .init(restoreDock: true, exit: true))
    }

    @Test func startupWithOdockuStays() {
        #expect(DockGuardPolicy.decide(.startup(odockuRunning: true)) == .init(restoreDock: false, exit: false))
    }

    @Test func lastWatchedProcessExitRestoresAndExits() {
        #expect(DockGuardPolicy.decide(.processExited(remaining: 0)) == .init(restoreDock: true, exit: true))
    }

    @Test func otherPeerExitWhileOdockuAliveChangesNothing() {
        #expect(DockGuardPolicy.decide(.processExited(remaining: 1)) == .init(restoreDock: false, exit: false))
    }
}
