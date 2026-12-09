import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Memory + GPU fractions for the hub gauges. Samples ~1 Hz, only between `start()` and `stop()`
/// (the one sanctioned polling loop: while the ring is visible).
@MainActor
@Observable
final class HubGaugeModel {
    private(set) var memory: Double?
    private(set) var gpu: Double?
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let service: any SystemStatsService

    init(service: any SystemStatsService = LiveSystemStatsService()) { self.service = service }

    /// False when the user turned the gauges off.
    var isEnabled: Bool { UserDefaults.standard.object(forKey: SettingsKey.showHubGauges) as? Bool ?? true }

    /// "Memory 62%, GPU 18%"; GPU shows "n/a" when unreadable.
    var summary: String {
        func pct(_ v: Double?) -> String { v.map { "\(Int(($0 * 100).rounded()))%" } ?? "n/a" }
        return "Memory \(pct(memory)), GPU \(pct(gpu))"
    }

    func start() {
        stop()
        guard isEnabled else { return }
        let service = service
        task = Task { [weak self] in
            while !Task.isCancelled {
                let sample = await Task.detached { (service.memoryUsedFraction(), service.gpuBusyFraction()) }.value
                guard !Task.isCancelled else { return }
                self?.memory = sample.0
                self?.gpu = sample.1
                try? await Task.sleep(for: .seconds(GlassTokens.Gauge.sampleInterval))
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
