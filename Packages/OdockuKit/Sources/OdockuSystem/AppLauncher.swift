import OdockuCore

/// Opens an app the way the Dock does: launch if needed, otherwise activate (unhiding it).
@MainActor
public protocol AppLauncher {
    func open(_ item: AppItem)
    /// Opens an inner-ring target: launches an app, or shows a folder in Finder.
    func open(_ target: InnerTarget)
}
