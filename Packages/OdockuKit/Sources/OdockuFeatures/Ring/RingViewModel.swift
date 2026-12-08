import Observation
import OdockuCore
import OdockuSystem

@MainActor
@Observable
final class RingViewModel {
    private(set) var model = RingModel(pinned: [], recent: [], running: [])
    private(set) var placements: [RingPlacement] = []
    var hoveredID: String?

    private let dockPrefs: any DockPrefsReading

    init(dockPrefs: any DockPrefsReading = LiveDockPrefs()) {
        self.dockPrefs = dockPrefs
    }

    /// Number of apps on the ring (pinned + recent/running).
    var appCount: Int { model.pinned.count + model.recent.count }

    func reload() {
        let items = dockPrefs.readItems()
        model = RingModel(
            pinned: items.pinned, recent: items.recent, running: AppMonitor.runningApps(),
            options: .init(showRecent: items.showRecents))
        placements = RingLayout.place(model.outerEntries)
    }

    func item(for placement: RingPlacement) -> RingItem? {
        guard case .item(let id) = placement.entry else { return nil }
        return model.item(id: id)
    }

    var hubTitle: String? {
        guard let id = hoveredID, let item = model.item(id: id) else { return nil }
        switch item {
        case .app(let app, _): return app.name
        case .bin: return "Bin"
        case .inner(let inner):
            let raw = inner.rawValue
            let spaced = raw.reduce(into: "") { $0 += ($1.isUppercase ? " " : "") + String($1) }
            return spaced.prefix(1).uppercased() + spaced.dropFirst().lowercased()
        }
    }
}
