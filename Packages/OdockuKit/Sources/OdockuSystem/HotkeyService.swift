import Carbon.HIToolbox
import OdockuCore
import os

/// Global hotkey via Carbon `RegisterEventHotKey` — needs no permission.
/// One hotkey for now (open ring); extend with an id → action map when more are needed.
@MainActor
public final class HotkeyService {
    public static let shared = HotkeyService()

    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private var action: (@MainActor () -> Void)?

    private init() {}

    private let log = Logger(subsystem: "app.odocku", category: "hotkey")

    /// Defaults to ⌥Space (design default). Returns false when another app already owns the combo
    /// (common for ⌥Space: launchers like Raycast/Alfred/ChatGPT/Search).
    @discardableResult
    public func register(
        keyCode: UInt32 = UInt32(kVK_Space),
        modifiers: UInt32 = UInt32(optionKey),
        action: @escaping @MainActor () -> Void
    ) -> Bool {
        unregister()
        self.action = action

        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        // Carbon delivers hotkey events on the main thread; the C callback can't capture context,
        // so it trampolines through the shared instance.
        let installStatus = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, _, _ in
                MainActor.assumeIsolated { HotkeyService.shared.action?() }
                return noErr
            },
            1, &spec, nil, &handlerRef)

        let id = EventHotKeyID(signature: OSType(0x4F44_4B55), id: 1)  // 'ODKU'
        let registerStatus = RegisterEventHotKey(keyCode, modifiers, id, GetApplicationEventTarget(), 0, &hotKeyRef)

        guard installStatus == noErr, registerStatus == noErr else {
            log.error("Hotkey unavailable (install \(installStatus), register \(registerStatus))")
            unregister()
            return false
        }
        log.info("Hotkey registered (keyCode \(keyCode), modifiers \(modifiers))")
        return true
    }

    /// Registers `combo`; false when another app owns it.
    @discardableResult
    public func register(_ combo: KeyCombo, action: @escaping @MainActor () -> Void) -> Bool {
        register(keyCode: combo.keyCode, modifiers: combo.modifiers.rawValue, action: action)
    }

    public func unregister() {
        if let hotKeyRef { UnregisterEventHotKey(hotKeyRef) }
        if let handlerRef { RemoveEventHandler(handlerRef) }
        hotKeyRef = nil
        handlerRef = nil
        action = nil
    }
}
