import AppKit
import OdockuCore

/// Presses the user's Spotlight shortcut, then ⌘1 once Spotlight is up, by posting key events
/// (needs Accessibility, which the middle-click trigger already asks for).
@MainActor
public struct LiveAppsGridOpener: AppsGridOpening {
    /// Spotlight needs a moment to come up before it takes ⌘1. A one-shot delay, not a timer.
    static let appsViewDelay: TimeInterval = 0.12
    private let shortcuts: any SystemShortcutsReader

    public init(shortcuts: any SystemShortcutsReader = LiveSystemShortcutsReader()) {
        self.shortcuts = shortcuts
    }

    public func open() -> Bool {
        guard AXIsProcessTrusted(), let spotlight = SpotlightAppsShortcut.spotlight(in: shortcuts.read()) else {
            return false
        }
        Self.press(spotlight)
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.appsViewDelay) {
            Self.press(SpotlightAppsShortcut.appsView)
        }
        return true
    }

    private static func press(_ combo: KeyCombo) {
        let source = CGEventSource(stateID: .hidSystemState)
        let flags = flags(for: combo.modifiers)
        for down in [true, false] {
            guard let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(combo.keyCode), keyDown: down)
            else { continue }
            event.flags = flags
            event.post(tap: .cghidEventTap)
        }
    }

    private static func flags(for modifiers: KeyCombo.Modifiers) -> CGEventFlags {
        var flags: CGEventFlags = []
        if modifiers.contains(.command) { flags.insert(.maskCommand) }
        if modifiers.contains(.option) { flags.insert(.maskAlternate) }
        if modifiers.contains(.control) { flags.insert(.maskControl) }
        if modifiers.contains(.shift) { flags.insert(.maskShift) }
        return flags
    }
}
