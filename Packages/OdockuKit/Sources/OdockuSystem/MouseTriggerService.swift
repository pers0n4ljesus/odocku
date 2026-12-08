import OdockuCore

/// Global mouse-button trigger (middle click). Needs Accessibility.
@MainActor
public protocol MouseTriggerService: AnyObject {
    var isRunning: Bool { get }
    /// `policy` is evaluated on each other-button press; a press it accepts runs `action` and is consumed.
    /// Returns false when the tap can't be created (no Accessibility).
    @discardableResult
    func start(
        policy: @escaping @MainActor () -> MouseTriggerPolicy,
        action: @escaping @MainActor () -> Void
    ) -> Bool
    func stop()
}
