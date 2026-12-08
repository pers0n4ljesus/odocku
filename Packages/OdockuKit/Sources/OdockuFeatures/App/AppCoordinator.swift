import AppKit
import Observation
import OdockuCore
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

    /// The active global shortcut; nil when the user cleared it.
    public private(set) var shortcut: KeyCombo?

    private var gesture = ShortcutGesture()
    private let mouseTrigger = LiveMouseTriggerService()
    private let systemShortcuts: SystemShortcutsReader = LiveSystemShortcutsReader()
    /// Used by the shortcut recorder so system shortcuts (Spotlight ⌘Space) reach it instead of firing.
    let keyCapture: KeyCaptureService = LiveKeyCaptureService()

    private init() {}

    public func start() {
        Theme.system.apply()
        shortcut = ShortcutStore.load()
        resumeShortcut()

        updateMouseTrigger()
        permissions.onRefresh = { [weak self] in self?.updateMouseTrigger() }

        // Dev/agent hook: `open Odocku.app --args -OdockuOpenRingOnLaunch YES` shows the ring immediately,
        // so UI can be screenshotted without sending a global hotkey.
        if UserDefaults.standard.bool(forKey: "OdockuOpenRingOnLaunch") {
            ring.show()
        }
    }

    public func stop() {
        mouseTrigger.stop()
        HotkeyService.shared.unregister()
        // M3: DockController.restore() — quitting must always bring the native Dock back.
    }

    /// Validates, conflict-checks and registers `combo` (nil clears). A failed attempt keeps the previous shortcut.
    public func setShortcut(_ combo: KeyCombo?) -> ShortcutResult {
        guard let combo else {
            HotkeyService.shared.unregister()
            gesture.reset()
            shortcut = nil
            hotkeyAvailable = true
            ShortcutStore.save(nil)
            return .ok
        }
        guard combo.isValid else { return .invalid }
        if combo != shortcut, let owner = ShortcutConflicts.owner(of: combo, in: systemShortcuts.read()) {
            return .conflict("Used by \(owner) — choose another")
        }
        gesture.reset()
        if HotkeyService.shared.register(combo, handler: { [weak self] in self?.handleHotkey($0) }) {
            shortcut = combo
            hotkeyAvailable = true
            ShortcutStore.save(combo)
            return .ok
        }
        resumeShortcut()
        return .conflict("Used by another app — choose another")
    }

    /// Unregisters the hotkey while the recorder listens, so pressing the current combo is captured.
    public func suspendShortcut() {
        HotkeyService.shared.unregister()
        gesture.reset()
    }

    /// Re-registers the stored shortcut after recording ends.
    public func resumeShortcut() {
        guard let shortcut else { return }
        gesture.reset()
        hotkeyAvailable = HotkeyService.shared.register(shortcut) { [weak self] in self?.handleHotkey($0) }
    }

    /// Behaviour is read per press so a settings change applies live without re-registering.
    private func handleHotkey(_ phase: HotkeyPhase) {
        let now = ProcessInfo.processInfo.systemUptime
        let action: ShortcutGesture.Action
        switch phase {
        case .pressed: action = gesture.press(behaviour: ShortcutBehaviour.load(), ringOpen: ring.isVisible, at: now)
        case .released: action = gesture.release(at: now)
        }
        switch action {
        case .open: ring.show()
        case .close: ring.hide()
        case .commit: ring.commitHovered()
        case .none: break
        }
    }

    /// Starts or stops the middle-click tap to match the Accessibility grant. Runs at launch and after every
    /// permissions refresh (event-driven); recreates a tap the system disabled, and retries a failed start.
    private func updateMouseTrigger() {
        if permissions.accessibilityGranted {
            guard !mouseTrigger.isRunning else { return }
            mouseTrigger.start(
                policy: { MouseTriggerPolicy(defaults: .standard) },
                action: { [weak self] in self?.ring.toggle() })
        } else {
            mouseTrigger.stop()
        }
    }
}
