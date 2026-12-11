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

    public let ring: RingPanelController
    public let permissions = LivePermissions()
    public let loginItem = LiveLoginItemService()
    /// Set by the app target (Sparkle); nil in tests and previews, which hides the update UI.
    public var updater: (any UpdateChecking)?
    let thumbnails: ThumbnailService
    private let dock = DockHidingCoordinator()
    private let settingsWindow = SettingsWindowController()
    private let onboardingWindow = OnboardingWindowController()
    /// Mirrors `dock.isHidden` so the menu bar checkmark updates (DockController isn't observable).
    public private(set) var dockHidden = false
    /// True when hiding was refused until the user allows Odocku's helper in Login Items.
    public private(set) var dockGuardNeedsApproval = false
    private let terminationSignal = TerminationSignalHandler()
    /// False when another app already owns the shortcut; the menu bar says so.
    public private(set) var hotkeyAvailable = true

    /// The active global shortcut; nil when the user cleared it.
    public private(set) var shortcut: KeyCombo?

    /// One gesture per trigger, so a held key and a held mouse button never confuse each other.
    private var keyGesture = ShortcutGesture()
    private var mouseGesture = ShortcutGesture()
    private let mouseTrigger = LiveMouseTriggerService()
    private let systemShortcuts: SystemShortcutsReader = LiveSystemShortcutsReader()
    /// Used by the shortcut recorder so system shortcuts (Spotlight ⌘Space) reach it instead of firing.
    let keyCapture: KeyCaptureService = LiveKeyCaptureService()

    @ObservationIgnored private lazy var hotCorner = HotCornerTrigger(
        open: { [weak self] in self?.ring.show() },
        isRingVisible: { [weak self] in self?.ring.isVisible ?? true })

    private init() {
        let thumbnails = LiveThumbnailService()
        self.thumbnails = thumbnails
        ring = RingPanelController(thumbnails: thumbnails)
        // Calls carry the session number, so this unordered Task can't wipe a newer session.
        ring.onHidden = { ended in Task { await thumbnails.endSession(ended) } }
        ring.openSettings = { [weak self] in self?.showSettings() }
    }

    public func start() {
        RingAppearance.migrateLegacySetting()  // old "Liquid Glass ring" toggle; before defaults are registered
        SettingsStore().registerDefaults()  // before anything reads a setting
        applyStoredTheme()
        shortcut = ShortcutStore.load()
        resumeShortcut()

        terminationSignal.start { NSApp.terminate(nil) }  // before hide(), so SIGTERM can't skip the restore
        // Restore (setting off) also repairs a Dock left hidden by a previous crash.
        dock.onChange = { [weak self] in self?.syncDockState() }
        if UserDefaults.standard.bool(forKey: SettingsKey.hideNativeDock) { dock.hide() } else { dock.restore() }

        hotCorner.start()
        AppMonitor.startTracking()  // reads every app's policy once now, not on the first ring opening
        updateMouseTrigger()
        permissions.onRefresh = { [weak self] in self?.updateMouseTrigger() }

        if !UserDefaults.standard.bool(forKey: SettingsKey.onboardingSeen) { showOnboarding() }

        // Dev/agent hook: `open Odocku.app --args -OdockuOpenRingOnLaunch YES` shows the ring immediately,
        // so UI can be screenshotted without sending a global hotkey.
        if UserDefaults.standard.bool(forKey: "OdockuOpenRingOnLaunch") {
            ring.show()
        }
    }

    public func stop() {
        ring.flushPendingPins()  // an edit made just before quitting still reaches the Dock
        dock.restore()  // first: quitting must always bring the native Dock back
        mouseTrigger.stop()
        hotCorner.stop()
        HotkeyService.shared.unregister()
    }

    /// Persists the "Hide macOS Dock" setting and applies it now.
    public func setDockHidden(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: SettingsKey.hideNativeDock)
        if on { dock.hide() } else { dock.restore() }
    }

    /// Copies the macOS Dock's pinned apps into Odocku's own list (Settings › Native Dock › Import).
    public func importFromMacDock() {
        PinnedAppsStore.save(LiveDockPrefs().readItems().pinned)
    }

    /// Persists "Keep in sync with macOS Dock". Turning it off with no own list imports first, so the ring never empties.
    public func setSyncWithMacDock(_ on: Bool) {
        if !on, PinnedAppsStore.load() == nil { importFromMacDock() }
        UserDefaults.standard.set(on, forKey: SettingsKey.syncWithMacDock)
    }

    /// Settings as a JSON file (General › Export…).
    public func exportSettings() throws -> Data { try SettingsStore().exportJSON() }

    /// Applies a settings file (General › Import…), then re-applies what is not observed live.
    public func importSettings(_ data: Data) throws -> SettingsImportReport {
        let report = try SettingsStore().importJSON(data)
        reapplySettings()
        return report
    }

    /// Restores every setting to its default (keeps pinned items) and brings the native Dock back.
    public func resetSettings() {
        SettingsStore().reset()
        reapplySettings()
    }

    /// Applies General › Theme (at launch, after import/reset).
    public func applyStoredTheme() {
        (Theme(rawValue: UserDefaults.standard.string(forKey: SettingsKey.theme) ?? "") ?? .system).apply()
    }

    /// Shortcut, Dock hiding and mouse trigger are applied imperatively; the hot corner follows `UserDefaults` itself.
    private func reapplySettings() {
        applyStoredTheme()
        shortcut = ShortcutStore.load()
        HotkeyService.shared.unregister()
        hotkeyAvailable = true
        resumeShortcut()
        if UserDefaults.standard.bool(forKey: SettingsKey.hideNativeDock) { dock.hide() } else { dock.restore() }
        updateMouseTrigger()
    }

    private func syncDockState() {
        dockHidden = dock.isHidden
        dockGuardNeedsApproval = dock.needsApproval
    }

    public func openLoginItemsSettings() { dock.openLoginItemsSettings() }

    /// Opens (or brings forward) Odocku's Settings window: menu bar, ring, relaunch.
    public func showSettings() { settingsWindow.show() }

    /// Opens the welcome guide (first launch; Settings › About › Show welcome guide again).
    public func showOnboarding() { onboardingWindow.show(coordinator: self) }

    /// Validates, conflict-checks and registers `combo` (nil clears). A failed attempt keeps the previous shortcut.
    public func setShortcut(_ combo: KeyCombo?) -> ShortcutResult {
        guard let combo else {
            HotkeyService.shared.unregister()
            keyGesture.reset()
            shortcut = nil
            hotkeyAvailable = true
            ShortcutStore.save(nil)
            return .ok
        }
        guard combo.isValid else { return .invalid }
        if combo != shortcut, let owner = ShortcutConflicts.owner(of: combo, in: systemShortcuts.read()) {
            return .conflict("Used by \(owner) — choose another")
        }
        keyGesture.reset()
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
        keyGesture.reset()
    }

    /// Re-registers the stored shortcut after recording ends.
    public func resumeShortcut() {
        guard let shortcut else { return }
        keyGesture.reset()
        hotkeyAvailable = HotkeyService.shared.register(shortcut) { [weak self] in self?.handleHotkey($0) }
    }

    private func handleHotkey(_ phase: TriggerPhase) {
        perform(keyGesture.handle(phase, behaviour: ShortcutBehaviour.load(), ringOpen: ring.isVisible, at: now))
    }

    private func handleMouse(_ phase: TriggerPhase) {
        if phase != .pressed { ring.endPointerHover() }
        perform(mouseGesture.handle(phase, behaviour: ShortcutBehaviour.load(), ringOpen: ring.isVisible, at: now))
    }

    /// Behaviour is read per event so a settings change applies live without re-registering.
    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }

    /// Drags of the held button: while peeking, the item under the pointer is the one a release opens.
    private func handleMouseDrag() {
        guard mouseGesture.isPeeking else { return }
        ring.hover(at: NSEvent.mouseLocation)
    }

    private func perform(_ action: ShortcutGesture.Action) {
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
            mouseGesture.reset()
            mouseTrigger.start(
                policy: { MouseTriggerPolicy(defaults: .standard) },
                handler: { [weak self] in self?.handleMouse($0) },
                onDrag: { [weak self] in self?.handleMouseDrag() })
        } else {
            mouseTrigger.stop()
            mouseGesture.reset()
        }
    }
}
