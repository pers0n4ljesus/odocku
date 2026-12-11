import OdockuCore

/// Launch at login for the main app (`SMAppService.mainApp`). The system status is the source of truth.
@MainActor
public protocol LoginItemService: AnyObject {
    var status: LoginItemStatus { get }
    /// Registers or unregisters; returns false on failure. Status is re-read either way.
    @discardableResult func setEnabled(_ enabled: Bool) -> Bool
    /// Re-reads the status from the system.
    func refresh()
    func openSettings()
}
