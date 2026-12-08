import OdockuCore

/// Captures the next key press system-wide, before macOS acts on system shortcuts (e.g. Spotlight's ⌘Space),
/// so the shortcut recorder can see and reject them. Needs Accessibility. Only runs while recording.
@MainActor
public protocol KeyCaptureService: AnyObject {
    /// Each key-down while `shouldCapture()` holds (and Odocku is active) is consumed and handed to `handler`
    /// on the main actor; all other keys pass through. Returns false when the tap can't be created.
    func start(
        shouldCapture: @escaping @MainActor () -> Bool, _ handler: @escaping @MainActor (KeyCombo) -> Void
    ) -> Bool
    func stop()
}
