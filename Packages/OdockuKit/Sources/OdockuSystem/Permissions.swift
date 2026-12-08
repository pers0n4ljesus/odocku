import OdockuCore

/// Query, request and deep-link the system permissions Odocku needs.
@MainActor
public protocol Permissions: AnyObject {
    func isGranted(_ kind: PermissionKind) -> Bool
    /// Shows the system prompt the first time; afterwards opens the Settings pane.
    func request(_ kind: PermissionKind)
    func openSettings(for kind: PermissionKind)
}
