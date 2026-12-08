import Foundation
import OdockuCore

/// Hides and restores the native Dock, persisting the user's original settings so they always come back.
@MainActor
public final class DockController {
    /// UserDefaults key (Odocku's own domain) holding the JSON-encoded `DockAutohide` originals while hidden.
    /// A future DockGuard reads this to restore the Dock after a crash.
    public static let originalsKey = "dockOriginals"

    private let store: DockAutohideStore
    private let defaults: UserDefaults

    public init(store: DockAutohideStore = LiveDockAutohideStore(), defaults: UserDefaults = .standard) {
        self.store = store
        self.defaults = defaults
    }

    /// True while Odocku holds saved originals, i.e. the Dock is hidden by us.
    public var isHidden: Bool { savedOriginals != nil }

    public func hide() {
        guard !store.isManaged else { return } // a profile owns these keys; writing would only restart the Dock
        let plan = DockHidePlanner.hide(live: store.read(), saved: savedOriginals)
        // Originals are persisted before anything is changed, so a crash can never lose them.
        if let saved = plan.saved { savedOriginals = saved }
        apply(plan)
    }

    public func restore() {
        let plan = DockHidePlanner.restore(live: store.read(), saved: savedOriginals)
        apply(plan)
        if plan.saved == nil { savedOriginals = nil }
    }

    private func apply(_ plan: DockHidePlan) {
        guard let write = plan.write else { return }
        store.write(write)
        store.restartDock()
    }

    private var savedOriginals: DockAutohide? {
        get { defaults.data(forKey: Self.originalsKey).flatMap { try? JSONDecoder().decode(DockAutohide.self, from: $0) } }
        set {
            if let newValue, let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: Self.originalsKey)
            } else {
                defaults.removeObject(forKey: Self.originalsKey)
            }
            defaults.synchronize()
        }
    }
}
