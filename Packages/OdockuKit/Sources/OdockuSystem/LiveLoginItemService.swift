import AppKit
import Observation
import OSLog
import OdockuCore
import ServiceManagement

/// Event-driven: re-reads the status when the app becomes active (the user may have toggled it in System Settings).
/// Independent of DockGuard: that is a separate `SMAppService.agent` registration.
@MainActor
@Observable
public final class LiveLoginItemService: LoginItemService {
    public private(set) var status: LoginItemStatus
    private let log = Logger(subsystem: "app.odocku.Odocku", category: "LoginItem")
    /// Lives for the app lifetime (owned by the coordinator singleton).
    @ObservationIgnored private var token: NSObjectProtocol?

    public init() {
        status = Self.read()
        token = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    @discardableResult
    public func setEnabled(_ enabled: Bool) -> Bool {
        var ok = true
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            ok = false
            log.error("Login item \(enabled ? "register" : "unregister") failed: \(error.localizedDescription)")
        }
        refresh()
        return ok
    }

    public func refresh() {
        let new = Self.read()
        if new != status { status = new }
    }

    public func openSettings() { SMAppService.openSystemSettingsLoginItems() }

    private static func read() -> LoginItemStatus {
        switch SMAppService.mainApp.status {
        case .enabled: .enabled
        case .requiresApproval: .requiresApproval
        case .notFound: .notFound
        default: .notRegistered
        }
    }
}
