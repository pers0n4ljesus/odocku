import Carbon.HIToolbox
import OdockuCore

/// Global hotkey via Carbon `RegisterEventHotKey` — needs no permission.
/// One hotkey for now (open ring); extend with an id → action map when more are needed.
@MainActor
public final class HotkeyService {
    public static let shared = HotkeyService()

    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private var action: (@MainActor () -> Void)?

    private init() {}

    /// Defaults to ⌥Space (design default).
    public func register(
        keyCode: UInt32 = UInt32(kVK_Space),
        modifiers: UInt32 = UInt32(optionKey),
        action: @escaping @MainActor () -> Void
    ) {
        unregister()
        self.action = action

        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        // Carbon delivers hotkey events on the main thread; the C callback can't capture context,
        // so it trampolines through the shared instance.
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, _, _ in
                MainActor.assumeIsolated { HotkeyService.shared.action?() }
                return noErr
            },
            1, &spec, nil, &handlerRef)

        let id = EventHotKeyID(signature: OSType(0x4F44_4B55), id: 1)  // 'ODKU'
        RegisterEventHotKey(keyCode, modifiers, id, GetApplicationEventTarget(), 0, &hotKeyRef)
    }

    public func unregister() {
        if let hotKeyRef { UnregisterEventHotKey(hotKeyRef) }
        if let handlerRef { RemoveEventHandler(handlerRef) }
        hotKeyRef = nil
        handlerRef = nil
        action = nil
    }
}
