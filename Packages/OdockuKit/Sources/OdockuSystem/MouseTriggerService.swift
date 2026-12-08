import OdockuCore

/// Global mouse-button trigger (middle click). Needs Accessibility.
@MainActor
public protocol MouseTriggerService: AnyObject {
    var isRunning: Bool { get }
    /// `policy` is evaluated on each other-button press; a press it accepts is consumed and reported to `handler`
    /// as `.pressed`, and that button's release as `.released` (also consumed), or `.cancelled` when its release
    /// can't be seen. While it is held, each drag calls `onDrag` (drags pass through). Returns false when the
    /// tap can't be created (no Accessibility).
    @discardableResult
    func start(
        policy: @escaping @MainActor () -> MouseTriggerPolicy,
        handler: @escaping @MainActor (TriggerPhase) -> Void,
        onDrag: @escaping @MainActor () -> Void
    ) -> Bool
    func stop()
}
