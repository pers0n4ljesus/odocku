import AppKit
import Observation
import OdockuDesign
import OdockuSystem

/// Composition root: owns long-lived services and wires triggers to features.
@MainActor
@Observable
public final class AppCoordinator {
    public static let shared = AppCoordinator()

    public let ring = RingPanelController()
    public let permissions = LivePermissions()
    /// False when another app already owns the shortcut; the menu bar says so.
    public private(set) var hotkeyAvailable = true

    private init() {}

    public func start() {
        Theme.system.apply()
        hotkeyAvailable = HotkeyService.shared.register { [weak self] in self?.ring.toggle() }

        // Dev/agent hook: `open Odocku.app --args -OdockuOpenRingOnLaunch YES` shows the ring immediately,
        // so UI can be screenshotted without sending a global hotkey.
        if UserDefaults.standard.bool(forKey: "OdockuOpenRingOnLaunch") {
            ring.show()
        }
    }

    public func stop() {
        HotkeyService.shared.unregister()
        // M3: DockController.restore() — quitting must always bring the native Dock back.
    }
}
