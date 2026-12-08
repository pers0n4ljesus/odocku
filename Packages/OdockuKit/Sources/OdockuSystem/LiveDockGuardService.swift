import Foundation
import OSLog
import ServiceManagement
import XPC

@MainActor
public final class LiveDockGuardService: DockGuardService {
    static let plistName = "app.odocku.Odocku.DockGuard.plist"
    static let serviceName = "app.odocku.Odocku.DockGuard"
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
        hello(on: connection ?? connect(), ready: ready)
    }

    private func connect() -> xpc_connection_t {
        let connection = xpc_connection_create_mach_service(Self.serviceName, DispatchQueue.main, 0)
        xpc_connection_set_event_handler(connection) { @Sendable event in
            nonisolated(unsafe) let event = event // delivered on the main queue, used only there
            MainActor.assumeIsolated { [weak self] in self?.connectionEvent(event) }
        }
        xpc_connection_resume(connection)
        self.connection = connection
        return connection
    }

    private func connectionEvent(_ event: xpc_object_t) {
        if xpc_equal(event, XPC_ERROR_CONNECTION_INTERRUPTED), let connection {
            // The helper died; launchd relaunches it on the next message. Re-arm, or give up on hiding.
            hello(on: connection) { [weak self] ok in if !ok { self?.lost() } }
        } else if xpc_equal(event, XPC_ERROR_CONNECTION_INVALID), connection != nil {
            lost()
        }
    }

    /// Any message launches the helper on demand; its reply means the exit watch on our pid is armed.
    private func hello(on connection: xpc_connection_t, ready: @escaping @MainActor (Bool) -> Void) {
        xpc_connection_send_message_with_reply(connection, xpc_dictionary_create(nil, nil, 0), .main) { @Sendable reply in
            let ok = xpc_get_type(reply) == XPC_TYPE_DICTIONARY
            MainActor.assumeIsolated { ready(ok) }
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
