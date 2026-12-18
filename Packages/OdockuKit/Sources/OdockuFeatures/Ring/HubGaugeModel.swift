import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Hub stats: CPU + GPU + RAM as percentages and live network throughput. Samples ~1 Hz, only between
/// `start()` and `stop()` (the one sanctioned polling loop: while the ring is visible). Nothing is sampled
/// when both system stats and network speed are off.
@MainActor
@Observable
final class HubGaugeModel {
    private(set) var memory: Double?
    private(set) var gpu: Double?
    private(set) var cpu: Double?
    private(set) var network: NetworkSpeed?
    /// Read from settings at `start()`; changing them applies the next time the ring opens.
    private(set) var style: HubStatsStyle = HubStatsStyle.load()
    private(set) var showNetworkSpeed: Bool = NetworkSpeed.loadEnabled()
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let service: any SystemStatsService

    init(service: any SystemStatsService = LiveSystemStatsService()) { self.service = service }

    var hasVisibleStats: Bool { style != .off || showNetworkSpeed }

    private static func pct(_ v: Double?, missing: String) -> String {
        v.map { "\(Int(($0 * 100).rounded()))%" } ?? missing
    }

    /// Accessibility summary of the visible hub stats.
    var textSummary: String {
        var parts: [String] = []
        if style == .text {
            parts.append(
                "CPU \(Self.pct(cpu, missing: "n/a")), GPU \(Self.pct(gpu, missing: "n/a")), RAM \(Self.pct(memory, missing: "n/a"))"
            )
        }
        if showNetworkSpeed {
            let down = network.map { NetworkSpeed.format($0.downloadBytesPerSec) } ?? "n/a"
            let up = network.map { NetworkSpeed.format($0.uploadBytesPerSec) } ?? "n/a"
            parts.append("Download \(down), Upload \(up)")
        }
        return parts.joined(separator: ", ")
    }

    func start() {
        stop()
        style = HubStatsStyle.load()
        showNetworkSpeed = NetworkSpeed.loadEnabled()
        guard hasVisibleStats else { return }
        let service = service
        let sampleSystem = style != .off
        let sampleNetwork = showNetworkSpeed
        task = Task { [weak self] in
            var previousCPU: CPUTicks?
            var previousNetwork: NetworkCounters?
            var previousTime: TimeInterval?
            var first = true
            while !Task.isCancelled {
                let sample = await Task.detached {
                    (
                        sampleSystem ? service.memoryUsedFraction() : nil,
                        sampleSystem ? service.gpuBusyFraction() : nil,
                        sampleSystem ? service.cpuTicks() : nil,
                        sampleNetwork ? service.networkCounters() : nil,
                        ProcessInfo.processInfo.systemUptime
                    )
                }.value
                guard !Task.isCancelled, let self else { return }
                if sampleSystem {
                    self.memory = sample.0
                    self.gpu = sample.1
                    if let previousCPU, let ticks = sample.2 {
                        self.cpu = SystemStats.cpuBusyFraction(previous: previousCPU, current: ticks)
                    }
                    previousCPU = sample.2
                }
                if sampleNetwork {
                    if let previousNetwork, let previousTime, let counters = sample.3 {
                        self.network = NetworkSpeed.rate(
                            previous: previousNetwork, current: counters, elapsed: sample.4 - previousTime)
                    }
                    previousNetwork = sample.3
                    previousTime = sample.4
                }
                // First CPU and network values need two samples: take the second one early so the text isn't a placeholder for long.
                let delay = first ? GlassTokens.Gauge.firstCPUSampleDelay : GlassTokens.Gauge.sampleInterval
                first = false
                try? await Task.sleep(for: .seconds(delay))
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
        cpu = nil  // previous counters live in the task, so they reset with it
        network = nil
    }
}
