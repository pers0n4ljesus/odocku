import AppKit
import OdockuCore
import os

/// Session `CGEventTap` for key-downs, on the main run loop. Exists only while the recorder is recording;
/// it never swallows keys meant for other apps (passes everything through unless Odocku is active).
/// The instance lives for the app's lifetime (owned by AppCoordinator), so the tap holds it unretained.
@MainActor
public final class LiveKeyCaptureService: KeyCaptureService {
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var handler: (@MainActor (KeyCombo) -> Void)?
    private var shouldCapture: (@MainActor () -> Bool)?

    private let log = Logger(subsystem: "app.odocku", category: "keycapture")

    public init() {}

    public func start(
        shouldCapture: @escaping @MainActor () -> Bool, _ handler: @escaping @MainActor (KeyCombo) -> Void
    ) -> Bool {
        stop()
        guard
            let tap = CGEvent.tapCreate(
                tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                eventsOfInterest: CGEventMask(1) << CGEventType.keyDown.rawValue,
                callback: { _, type, event, userInfo in
                    guard let userInfo else { return Unmanaged.passUnretained(event) }
                    let service = Unmanaged<LiveKeyCaptureService>.fromOpaque(userInfo).takeUnretainedValue()
                    let consume = MainActor.assumeIsolated { service.handle(type: type, event: event) }
                    return consume ? nil : Unmanaged.passUnretained(event)
                },
                userInfo: Unmanaged.passUnretained(self).toOpaque())
        else {
            log.error("Key capture tap unavailable (Accessibility not granted?)")
            return false
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        self.tap = tap
        self.source = source
        self.handler = handler
        self.shouldCapture = shouldCapture
        return true
    }

    public func stop() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        tap = nil
        source = nil
        handler = nil
        shouldCapture = nil
    }

    /// Returns true to consume the event.
    private func handle(type: CGEventType, event: CGEvent) -> Bool {
        switch type {
        case .keyDown:
            // Keys typed into other apps (or their non-activating panels) always pass through.
            guard NSApp.isActive, let handler, let shouldCapture, shouldCapture() else { return false }
            let combo = KeyCombo(
                keyCode: UInt32(event.getIntegerValueField(.keyboardEventKeycode)),
                modifiers: Self.modifiers(from: event.flags))
            // Handle after returning: every key press system-wide waits on this callback.
            // Re-check on delivery: a key pressed mid app-switch must not become the shortcut.
            DispatchQueue.main.async {
                guard NSApp.isActive, shouldCapture() else { return }
                handler(combo)
            }
            return true
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap, AXIsProcessTrusted() { CGEvent.tapEnable(tap: tap, enable: true) }
            return false
        default:
            return false
        }
    }

    private static func modifiers(from flags: CGEventFlags) -> KeyCombo.Modifiers {
        var m: KeyCombo.Modifiers = []
        if flags.contains(.maskCommand) { m.insert(.command) }
        if flags.contains(.maskAlternate) { m.insert(.option) }
        if flags.contains(.maskControl) { m.insert(.control) }
        if flags.contains(.maskShift) { m.insert(.shift) }
        return m
    }
}
