import AppKit
import Foundation
import OdockuCore
import OdockuSystem
import XPC

/// Listens on the Mach service and watches each connecting peer's process for exit. Event-driven, no timers.
@MainActor
final class DockGuardRuntime {
    private var listener: xpc_connection_t?
    /// Exit sources keyed by peer pid. Kept after the peer's connection closes (Odocku stopped hiding but
    /// still runs), so its eventual quit or crash is still seen.
    private var watched: [pid_t: DispatchSourceProcess] = [:]

    func start() {
        // Startup with Odocku absent: it crashed or lost power while hiding; restore and leave.
        // Otherwise watch the running instances straight away (RunAtLoad at login may precede their hello).
        let running = OdockuProcess.runningPIDs
        handle(DockGuardPolicy.decide(.startup(odockuRunning: !running.isEmpty)))
        running.forEach(watch)

        let listener = xpc_connection_create_mach_service(
            OdockuProcess.serviceName, DispatchQueue.main, UInt64(XPC_CONNECTION_MACH_SERVICE_LISTENER))
        xpc_connection_set_event_handler(listener) { event in
            nonisolated(unsafe) let event = event // delivered on the main queue, used only there
            MainActor.assumeIsolated { [weak self] in self?.accept(event) }
        }
        _ = xpc_connection_set_peer_code_signing_requirement(listener, OdockuProcess.peerRequirement)
        xpc_connection_resume(listener)
        self.listener = listener
    }

    private func accept(_ peer: xpc_object_t) {
        guard xpc_get_type(peer) == XPC_TYPE_CONNECTION else { return }
        // Peers default to a background queue; pin them to main so handlers can assume MainActor.
        xpc_connection_set_target_queue(peer, .main)
        nonisolated(unsafe) let peer = peer
        xpc_connection_set_event_handler(peer) { @Sendable message in
            guard xpc_get_type(message) == XPC_TYPE_DICTIONARY else { return } // errors: the process is watched
            nonisolated(unsafe) let message = message
            MainActor.assumeIsolated { [weak self] in self?.hello(message, from: peer) }
        }
        xpc_connection_resume(peer)
    }

    /// Arm the exit watch first, then reply: the app hides the Dock only after this reply.
    private func hello(_ message: xpc_object_t, from peer: xpc_connection_t) {
        watch(xpc_connection_get_pid(peer))
        if let reply = xpc_dictionary_create_reply(message) { xpc_connection_send_message(peer, reply) }
    }

    private func watch(_ pid: pid_t) {
        guard pid > 0, watched[pid] == nil else { return }
        let source = DispatchSource.makeProcessSource(identifier: pid, eventMask: .exit, queue: .main)
        source.setEventHandler {
            MainActor.assumeIsolated { [weak self] in self?.exited(pid) }
        }
        source.resume()
        watched[pid] = source
        // The peer may have died between connecting and arming the source; kqueue won't report that.
        if kill(pid, 0) != 0, errno == ESRCH { exited(pid) }
    }

    private func exited(_ pid: pid_t) {
        guard let source = watched.removeValue(forKey: pid) else { return }
        source.cancel()
        handle(DockGuardPolicy.decide(.processExited(remaining: watched.count)))
    }

    private func handle(_ decision: DockGuardPolicy.Decision) {
        if decision.restoreDock, let defaults = UserDefaults(suiteName: OdockuProcess.bundleID) {
            DockController(defaults: defaults).restore()
        }
        if decision.exit { exit(0) }
    }
}
