import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Hub stats: memory + GPU (fluid), or CPU + GPU + RAM (text). Samples ~1 Hz, only between `start()` and `stop()`
/// (the one sanctioned polling loop: while the ring is visible). Nothing is sampled when the style is `.off`.
@MainActor
@Observable
final class HubGaugeModel {
    private(set) var memory: Double?
    private(set) var gpu: Double?
    private(set) var cpu: Double?
    /// Read from settings at `start()`; changing it applies the next time the ring opens.
    private(set) var style: HubStatsStyle = HubStatsStyle.load()
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let service: any SystemStatsService

    init(service: any SystemStatsService = LiveSystemStatsService()) { self.service = service }

    private static func pct(_ v: Double?, missing: String) -> String { v.map { "\(Int(($0 * 100).rounded()))%" } ?? missing }

    /// "Memory 62%, GPU 18%"; GPU shows "n/a" when unreadable.
    var summary: String {
        "Memory \(Self.pct(memory, missing: "n/a")), GPU \(Self.pct(gpu, missing: "n/a"))"
    }

    /// "CPU 12%, GPU 8%, RAM 62%"; "n/a" when unreadable.
    var textSummary: String {
        "CPU \(Self.pct(cpu, missing: "n/a")), GPU \(Self.pct(gpu, missing: "n/a")), RAM \(Self.pct(memory, missing: "n/a"))"
    }

    func start() {
        stop()
        style = HubStatsStyle.load()
        guard style != .off else { return }
        let service = service
        let wantsCPU = style == .text
        task = Task { [weak self] in
            var previous: CPUTicks?
            var first = true
            while !Task.isCancelled {
                let sample = await Task.detached { (service.memoryUsedFraction(), service.gpuBusyFraction(), wantsCPU ? service.cpuTicks() : nil) }.value
                guard !Task.isCancelled, let self else { return }
                self.memory = sample.0
                self.gpu = sample.1
                if wantsCPU {
                    if let previous, let ticks = sample.2 { self.cpu = SystemStats.cpuBusyFraction(previous: previous, current: ticks) }
                    previous = sample.2
                }
                // The first CPU value needs two samples: take the second one early so the text isn't a placeholder for long.
                let delay = first && wantsCPU ? GlassTokens.Gauge.firstCPUSampleDelay : GlassTokens.Gauge.sampleInterval
                first = false
                try? await Task.sleep(for: .seconds(delay))
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
        cpu = nil  // previous ticks live in the task, so they reset with it
    }
}
