import OdockuCore

/// Opens an app the way the Dock does: launch if needed, otherwise activate (unhiding it).
@MainActor
public protocol AppLauncher {
    func open(_ item: AppItem)
}
