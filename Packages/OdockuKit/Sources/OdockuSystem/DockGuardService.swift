/// The crash-safety helper: a launchd agent that restores the Dock if Odocku dies while it is hidden.
@MainActor
public protocol DockGuardService: AnyObject {
    /// True when the agent is registered and approved in Login Items.
    var isEnabled: Bool { get }
    /// Registers the agent if needed; returns whether it is now enabled. Never throws to the UI.
    func register() -> Bool
    /// Opens the Mach connection (launching the helper on demand) and asks it to watch us.
    /// `ready(true)` only after the helper replied that its exit watch is armed; `ready(false)` if it never will.
    func attach(ready: @escaping @MainActor (Bool) -> Void)
    func detach()
    /// Called when the connection becomes invalid (agent disabled or unloaded): nothing is watching any more.
    var onLost: (@MainActor () -> Void)? { get set }
    func openLoginItemsSettings()
}
