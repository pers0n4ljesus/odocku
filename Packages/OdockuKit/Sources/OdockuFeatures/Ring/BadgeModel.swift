import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Dock notification badges for ring apps (`AppItem.id` to label). Reads ~1 Hz, only between `start()` and `stop()`
/// (the sanctioned "ring is visible" refresh, like `HubGaugeModel`). Nothing is read when the setting is off.
@MainActor
@Observable
final class BadgeModel {
    private(set) var labels: [String: String] = [:]
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let service: any BadgeService

    init(service: any BadgeService = LiveBadgeService()) { self.service = service }

    static var isEnabled: Bool { UserDefaults.standard.object(forKey: SettingsKey.notificationBadges) as? Bool ?? true }

    func start(apps: @escaping @MainActor () -> [AppItem]) {
        stop()
        if !labels.isEmpty { labels = [:] }
        guard Self.isEnabled else { return }
        let service = service
        task = Task { [weak self] in
            while !Task.isCancelled {
                let current = apps()
                let read = Task.detached { DockBadge.match(labels: service.badges(), apps: current) }
                let matched = await withTaskCancellationHandler { await read.value } onCancel: { read.cancel() }
                guard !Task.isCancelled, let self else { return }
                if matched != self.labels { self.labels = matched }
                try? await Task.sleep(for: .seconds(GlassTokens.Gauge.sampleInterval))
            }
        }
    }

    /// Cancels the loop and any read in flight. Labels stay until the next `start()` so they fade out with the ring.
    func stop() {
        task?.cancel()
        task = nil
    }
}
