import OdockuCore

/// Query, request and deep-link the system permissions Odocku needs.
@MainActor
public protocol Permissions: AnyObject {
    func isGranted(_ kind: PermissionKind) -> Bool
    /// Clears a stale grant left by another build, then shows the system prompt (or the Settings pane).
    func request(_ kind: PermissionKind)
    func openSettings(for kind: PermissionKind)
}
