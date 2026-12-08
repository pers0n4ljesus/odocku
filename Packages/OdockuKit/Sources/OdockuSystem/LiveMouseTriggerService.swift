import AppKit
import OdockuCore
import os

/// `CGEventTap` on the main run loop, so the C callback runs on the main thread.
/// The instance lives for the app's lifetime (owned by AppCoordinator), so the tap holds it unretained.
@MainActor
public final class LiveMouseTriggerService: MouseTriggerService {
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var policy: (@MainActor () -> MouseTriggerPolicy)?
    private var action: (@MainActor () -> Void)?
    /// Button whose `otherMouseDown` we consumed; its matching up is consumed too.
    private var consumedButton: Int64?

    private let log = Logger(subsystem: "app.odocku", category: "mouse")

    public init() {}

    /// False once the system has disabled the tap (e.g. Accessibility revoked), so callers recreate it.
    public var isRunning: Bool { tap.map { CGEvent.tapIsEnabled(tap: $0) } ?? false }

    @discardableResult
    public func start(
        policy: @escaping @MainActor () -> MouseTriggerPolicy,
        action: @escaping @MainActor () -> Void
    ) -> Bool {
        stop()
        let mask =
            (CGEventMask(1) << CGEventType.otherMouseDown.rawValue)
            | (CGEventMask(1) << CGEventType.otherMouseUp.rawValue)
        guard
            let tap = CGEvent.tapCreate(
                tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                eventsOfInterest: mask,
                callback: { _, type, event, userInfo in
                    guard let userInfo else { return Unmanaged.passUnretained(event) }
                    let service = Unmanaged<LiveMouseTriggerService>.fromOpaque(userInfo).takeUnretainedValue()
                    let consume = MainActor.assumeIsolated { service.handle(type: type, event: event) }
                    return consume ? nil : Unmanaged.passUnretained(event)
                },
                userInfo: Unmanaged.passUnretained(self).toOpaque())
        else {
            log.error("Event tap unavailable (Accessibility not granted?)")
            return false
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        self.tap = tap
        self.source = source
        self.policy = policy
        self.action = action
        log.info("Mouse trigger started")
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
        policy = nil
        action = nil
        consumedButton = nil
    }

    /// Returns true to consume the event.
    private func handle(type: CGEventType, event: CGEvent) -> Bool {
        switch type {
        case .otherMouseDown:
            let button = event.getIntegerValueField(.mouseEventButtonNumber)
            // A new down means any earlier consumed press is over, even if we never saw its up.
            if consumedButton == button { consumedButton = nil }
            let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
            guard let policy, policy().shouldTrigger(button: button, frontmostBundleID: front) else { return false }
            consumedButton = button
            // Run the action after returning: every mouse event system-wide waits on this callback.
            if let action { DispatchQueue.main.async { action() } }
            return true
        case .otherMouseUp:
            let button = event.getIntegerValueField(.mouseEventButtonNumber)
            guard consumedButton == button else { return false }
            consumedButton = nil
            return true
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            consumedButton = nil
            guard AXIsProcessTrusted() else {
                // Accessibility revoked: tear down after returning; the coordinator recreates it on re-grant.
                log.error("Event tap disabled: Accessibility revoked")
                DispatchQueue.main.async { [weak self] in self?.stop() }
                return false
            }
            log.error("Event tap disabled by system (\(type.rawValue)); re-enabling")
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return false
        default:
            return false
        }
    }
}
