/// Which half of a press-and-release trigger (global hotkey or mouse button) an event is.
public enum TriggerPhase: Sendable {
    case pressed, released
    /// The press ended without a release we saw (e.g. the event tap was disabled mid-hold): forget it.
    case cancelled
}
