import AppKit
import ApplicationServices
import CoreGraphics
import Observation
import OSLog
import OdockuCore

/// Live TCC status. Event-driven: refreshes on the AX trust-change distributed notification and on app activation.
@MainActor
@Observable
public final class LivePermissions: Permissions {
    public private(set) var accessibilityGranted: Bool
    public private(set) var screenRecordingGranted: Bool

    private let log = Logger(subsystem: "app.odocku", category: "permissions")
    /// Observer tokens live for the app lifetime (this object is owned by the coordinator singleton).
    /// Called after every refresh, even when nothing changed, so dependants can recover state that a
    /// quick revoke-and-regrant would hide from value observation.
    @ObservationIgnored public var onRefresh: (@MainActor () -> Void)?
    @ObservationIgnored private var tokens: [(center: NotificationCenter, token: NSObjectProtocol)] = []

    public init() {
        accessibilityGranted = AXIsProcessTrusted()
        screenRecordingGranted = CGPreflightScreenCaptureAccess()
        let distributed = DistributedNotificationCenter.default()
        observe(distributed, name: Notification.Name("com.apple.accessibility.api")) { [weak self] in
            self?.refresh()
            // The trust value lags the notification slightly; one-shot re-check, not a loop.
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(250))
                self?.refresh()
            }
        }
        observe(NotificationCenter.default, name: NSApplication.didBecomeActiveNotification) { [weak self] in
            self?.refresh()
        }
    }

    public func isGranted(_ kind: PermissionKind) -> Bool {
        switch kind {
        case .accessibility: accessibilityGranted
        case .screenRecording: screenRecordingGranted
        }
    }

    /// Clears any stale row this app left behind (see `PermissionReset`), then asks: the system prompt for
    /// Accessibility, or Screen Recording's (System Settings when macOS no longer prompts). Granted: does nothing.
    public func request(_ kind: PermissionKind) {
        guard !isGranted(kind) else { return }
        let bundleID = Bundle.main.bundleIdentifier ?? "app.odocku.Odocku"
        Task { @MainActor [weak self] in
            await PermissionReset.reset(kind, bundleID: bundleID)
            switch kind {
            case .accessibility:
                _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
            case .screenRecording:
                if !CGRequestScreenCaptureAccess() { self?.openSettings(for: kind) }
            }
            self?.refresh()
        }
    }

    public func openSettings(for kind: PermissionKind) {
        NSWorkspace.shared.open(kind.settingsURL)
    }

    /// Re-reads both statuses (also done on app activation and AX trust changes).
    public func refresh() {
        let ax = AXIsProcessTrusted()
        let sr = CGPreflightScreenCaptureAccess()
        if ax != accessibilityGranted {
            log.info("Accessibility granted: \(ax)")
            accessibilityGranted = ax
        }
        if sr != screenRecordingGranted {
            log.info("Screen Recording granted: \(sr)")
            screenRecordingGranted = sr
        }
        onRefresh?()
    }

    private func observe(_ center: NotificationCenter, name: Notification.Name, _ handler: @escaping @MainActor () -> Void) {
        let token = center.addObserver(forName: name, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { handler() }
        }
        tokens.append((center, token))
    }
}
