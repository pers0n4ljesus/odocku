import AppKit
import OSLog
import Observation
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
        refreshRegistrationIfNeeded()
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
            if enabled {
                if SMAppService.mainApp.status == .enabled { try? SMAppService.mainApp.unregister() }
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            ok = false
            log.error("Login item \(enabled ? "register" : "unregister") failed: \(error.localizedDescription)")
        }
        refresh()
        return ok
    }

    /// Re-registers once per Release build in `/Applications/Odocku.app` when already enabled so BTM
    /// doesn't keep a stale Team ID or path from an earlier Debug/ad-hoc build.
    private func refreshRegistrationIfNeeded() {
        guard status == .enabled, Bundle.main.bundleURL.path == "/Applications/Odocku.app" else { return }
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        let key = "OdockuLoginItemRefreshedBuild"
        guard !build.isEmpty, UserDefaults.standard.string(forKey: key) != build else { return }
        try? SMAppService.mainApp.unregister()
        do {
            try SMAppService.mainApp.register()
            UserDefaults.standard.set(build, forKey: key)
        } catch {
            log.error("Login item refresh failed: \(error.localizedDescription)")
        }
        refresh()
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
