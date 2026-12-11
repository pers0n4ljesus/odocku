import Foundation
import OSLog
import ServiceManagement
import XPC

@MainActor
public final class LiveDockGuardService: DockGuardService {
    static let plistName = "app.odocku.Odocku.DockGuard.plist"
    static let serviceName = "app.odocku.Odocku.DockGuard"
    /// How long a hello may go unanswered before the helper counts as unreachable.
    static let helloTimeout: TimeInterval = 3
    /// After the helper died, launchd may hold its respawn back for 10 s; wait past that before giving up.
    static let rearmTimeout: TimeInterval = 15
    /// Pause before each re-registration tried when the helper does not answer (see `attach(repairs:ready:)`).
    /// After an update, macOS can take several seconds to record the new helper's signature.
    static let repairDelays: [TimeInterval] = [0, 10, 20]
    private let log = Logger(subsystem: "app.odocku.Odocku", category: "DockGuard")
    private var connection: xpc_connection_t?
    public var onLost: (@MainActor () -> Void)?

    public init() {}

    private var agent: SMAppService { SMAppService.agent(plistName: Self.plistName) }

    public var isEnabled: Bool { agent.status == .enabled }

    public func register() -> Bool {
        switch agent.status {
        case .notRegistered, .notFound:
            do { try agent.register() } catch { log.error("DockGuard register failed: \(error.localizedDescription)") }
        default: break
        }
        return isEnabled
    }

    public func attach(ready: @escaping @MainActor (Bool) -> Void) {
        attach(repairs: Self.repairDelays[...], ready: ready)
    }

    /// launchd can hold a stale job for the agent (after the app moved, was updated or changed signer): it then
    /// never spawns the helper, and the hello goes unanswered. Registering again resubmits the job. Seen on
    /// macOS 26 with ad-hoc builds, whose launch constraint pins the helper's cdhash: right after an update the
    /// resubmitted job can still carry the old cdhash for a few seconds, hence the growing pauses. Bounded: one
    /// deadline per try, never a repeating timer; after the last try hiding is refused (the Dock stays).
    private func attach(repairs: ArraySlice<TimeInterval>, ready: @escaping @MainActor (Bool) -> Void) {
        hello(on: connection ?? connect()) { [weak self] ok in
            guard let self, !ok, let delay = repairs.first else { return ready(ok) }
            log.error("DockGuard did not answer; re-registering the agent in \(Int(delay)) s")
            detach()
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                MainActor.assumeIsolated { [weak self] in
                    self?.reregister { [weak self] in self?.attach(repairs: repairs.dropFirst(), ready: ready) }
                }
            }
        }
    }

    /// Unregisters and waits until the old job is gone (registering right away revives the stale record),
    /// then registers again so launchd records the helper's current signature.
    private func reregister(then next: @escaping @MainActor () -> Void) {
        agent.unregister { [weak self] error in
            if let error { Logger(subsystem: "app.odocku.Odocku", category: "DockGuard").error(
                "DockGuard unregister failed: \(error.localizedDescription)") }
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    guard let self else { return }
                    do { try self.agent.register() } catch {
                        self.log.error("DockGuard register failed: \(error.localizedDescription)")
                    }
                    next()
                }
            }
        }
    }

    private func connect() -> xpc_connection_t {
        let connection = xpc_connection_create_mach_service(Self.serviceName, DispatchQueue.main, 0)
        nonisolated(unsafe) let source = connection  // used only on the main queue, to tell old connections apart
        xpc_connection_set_event_handler(connection) { @Sendable event in
            nonisolated(unsafe) let event = event  // delivered on the main queue, used only there
            MainActor.assumeIsolated { [weak self] in
                // A connection we already replaced (re-register) or cancelled must not report a loss.
                guard let self, let current = self.connection, current === source else { return }
                connectionEvent(event)
            }
        }
        xpc_connection_resume(connection)
        self.connection = connection
        return connection
    }

    private func connectionEvent(_ event: xpc_object_t) {
        if xpc_equal(event, XPC_ERROR_CONNECTION_INTERRUPTED), let connection {
            // The helper died; launchd relaunches it on the next message. Re-arm, or give up on hiding.
            hello(on: connection, timeout: Self.rearmTimeout) { [weak self] ok in if !ok { self?.lost() } }
        } else if xpc_equal(event, XPC_ERROR_CONNECTION_INVALID) {
            lost()
        }
    }

    /// Any message launches the helper on demand; its reply means the exit watch on our pid is armed.
    /// A helper launchd can't spawn leaves the message pending forever, so an unanswered hello counts as a
    /// failure after `timeout` (a one-shot deadline, not polling). `ready` is called exactly once.
    private func hello(
        on connection: xpc_connection_t, timeout: TimeInterval = helloTimeout,
        ready: @escaping @MainActor (Bool) -> Void
    ) {
        let once = ReplyOnce(ready)
        xpc_connection_send_message_with_reply(connection, xpc_dictionary_create(nil, nil, 0), .main) {
            @Sendable reply in
            let ok = xpc_get_type(reply) == XPC_TYPE_DICTIONARY
            MainActor.assumeIsolated { once.call(ok) }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout) {
            MainActor.assumeIsolated { once.call(false) }
        }
    }

    private func lost() {
        log.error("DockGuard connection lost")
        detach()
        onLost?()
    }

    public func detach() {
        guard let connection else { return }
        self.connection = nil
        xpc_connection_cancel(connection)
    }

    public func openLoginItemsSettings() { SMAppService.openSystemSettingsLoginItems() }
}
