/// What the DockGuard helper should do after an event. Pure so the helper's main loop stays trivial.
///
/// The helper watches the *process* of every peer that connects (kqueue exit events), not the XPC
/// connection: a connection also closes when Odocku stops hiding while it keeps running, and
/// `NSRunningApplication` can still list a just-crashed app. A process exit is unambiguous.
public enum DockGuardPolicy {
    public enum Event: Sendable, Equatable {
        /// The helper just launched (login after a crash/power loss, or on demand from the app).
        case startup(odockuRunning: Bool)
        /// A watched peer process exited; `remaining` watched processes are still alive.
        case processExited(remaining: Int)
    }

    public struct Decision: Sendable, Equatable {
        public let restoreDock: Bool
        public let exit: Bool
    }

    /// Restore (a no-op after a clean quit, which already restored) and exit once nothing is left to watch.
    /// A spoofed or second peer exiting while Odocku's own process lives changes nothing.
    public static func decide(_ event: Event) -> Decision {
        switch event {
        case .startup(let running): Decision(restoreDock: !running, exit: !running)
        case .processExited(let remaining): Decision(restoreDock: remaining == 0, exit: remaining == 0)
        }
    }
}
