/// Notifies when the macOS Dock's preferences file changes.
@MainActor
public protocol DockPrefsWatcher: AnyObject {
    /// Starts watching; `onChange` runs on the main actor, at most once per main-queue turn.
    func start(onChange: @escaping @MainActor () -> Void)
    func stop()
}
