import OdockuCore

/// Memory, GPU, CPU load and network byte counters for the hub. Nil when unavailable.
public protocol SystemStatsService: Sendable {
    /// 0…1, like Activity Monitor's "Memory Used".
    func memoryUsedFraction() -> Double?
    /// 0…1 GPU busy.
    func gpuBusyFraction() -> Double?
    /// Cumulative CPU ticks; diff two samples with `SystemStats.cpuBusyFraction`.
    func cpuTicks() -> CPUTicks?
    /// Cumulative interface rx/tx byte counters; diff two samples with `NetworkSpeed.rate`.
    func networkCounters() -> NetworkCounters?
}
