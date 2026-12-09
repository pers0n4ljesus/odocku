import OdockuSystem

/// Hides/restores the native Dock, but only while the DockGuard crash fallback is armed.
@MainActor
final class DockHidingCoordinator {
    private let dock: DockController
    private let watcher: any DockPrefsWatcher
    private var guardService: DockGuardService
    /// The latest request; a guard reply that arrives after the user turned hiding off must not hide.
    private var wantsHidden = false

    /// True when hiding was refused because the DockGuard helper isn't approved or didn't answer.
    private(set) var needsApproval = false
    /// Called whenever `isHidden` or `needsApproval` may have changed (guard replies arrive later).
    var onChange: (@MainActor () -> Void)?

    init(dock: DockController = DockController(), guardService: DockGuardService = LiveDockGuardService(),
         watcher: any DockPrefsWatcher = LiveDockPrefsWatcher()) {
        self.dock = dock
        self.watcher = watcher
        self.guardService = guardService
        self.guardService.onLost = { [weak self] in self?.refuse() }
    }

    var isHidden: Bool { dock.isHidden }

    func hide() {
        wantsHidden = true
        guard guardService.register() else { return refuse() } // the fallback is non-optional
        needsApproval = false
        // Hide only once the helper confirms it is watching our pid.
        guardService.attach { [weak self] ready in
            guard let self, wantsHidden else { return }
            if ready { dock.hide(); watchDockPrefs(); onChange?() } else { refuse() }
        }
    }

    func restore() {
        wantsHidden = false
        watcher.stop() // before restore, so our own restore isn't fought
        dock.restore() // first: the Dock must come back even if detaching misbehaves
        guardService.detach()
        onChange?()
    }

    /// Something (⌥⌘D, System Settings) changed the Dock prefs while we hide it: hide again. Saved originals stay.
    func reassertIfHidden() {
        guard wantsHidden, dock.isHidden else { return }
        dock.hide() // writes only when the live prefs left our hidden state
        onChange?()
    }

    private func watchDockPrefs() {
        watcher.start { [weak self] in self?.reassertIfHidden() }
    }

    /// No guard: show the Dock (also repairs one left hidden earlier) and ask for approval.
    private func refuse() {
        watcher.stop()
        dock.restore()
        guardService.detach()
        needsApproval = true
        onChange?()
    }

    func openLoginItemsSettings() { guardService.openLoginItemsSettings() }
}
