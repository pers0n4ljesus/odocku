/// Memory and GPU load for the hub gauges. Both nil when unavailable.
public protocol SystemStatsService: Sendable {
    /// 0…1, like Activity Monitor's "Memory Used".
    func memoryUsedFraction() -> Double?
    /// 0…1 GPU busy.
    func gpuBusyFraction() -> Double?
}
