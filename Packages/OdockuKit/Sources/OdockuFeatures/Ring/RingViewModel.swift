import Observation
import OdockuCore
import OdockuSystem

@MainActor
@Observable
final class RingViewModel {
    private(set) var apps: [AppItem] = []
    private(set) var placements: [RingPlacement] = []
    var hoveredID: String?

    /// Max outer slots before "When the ring is full" kicks in (M5). Matches the design's 16-unit track.
    private let capacity = 16

    func reload() {
        apps = Array(AppMonitor.runningApps().prefix(capacity))
        placements = RingLayout.place(apps.map { .item(id: $0.id) })
    }

    func app(for placement: RingPlacement) -> AppItem? {
        guard case .item(let id) = placement.entry else { return nil }
        return apps.first { $0.id == id }
    }

    var hubTitle: String? { apps.first { $0.id == hoveredID }?.name }
}
