import OdockuCore

/// Memory, GPU and CPU load for the hub. Both nil when unavailable.
public protocol SystemStatsService: Sendable {
    /// 0…1, like Activity Monitor's "Memory Used".
    func memoryUsedFraction() -> Double?
    /// 0…1 GPU busy.
    func gpuBusyFraction() -> Double?
    /// Cumulative CPU ticks; diff two samples with `SystemStats.cpuBusyFraction`.
    func cpuTicks() -> CPUTicks?
}
