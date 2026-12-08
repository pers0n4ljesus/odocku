/// Outcome of `AppCoordinator.setShortcut`.
public enum ShortcutResult: Equatable, Sendable {
    case ok
    case invalid
    /// Caption for the recorder's conflict state, e.g. "Used by Spotlight — choose another".
    case conflict(String)
}
