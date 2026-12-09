import Foundation

/// Virtual-memory page counts, as reported by `host_statistics64(HOST_VM_INFO64)`.
public struct VMPageCounts: Sendable, Equatable {
    public var internalPages: UInt64   // "app" memory (anonymous pages)
    public var purgeablePages: UInt64
    public var wiredPages: UInt64
    public var compressorPages: UInt64
    public var pageSize: UInt64

    public init(internalPages: UInt64, purgeablePages: UInt64, wiredPages: UInt64, compressorPages: UInt64, pageSize: UInt64) {
        self.internalPages = internalPages
        self.purgeablePages = purgeablePages
        self.wiredPages = wiredPages
        self.compressorPages = compressorPages
        self.pageSize = pageSize
    }
}

/// Cumulative CPU tick counters, as reported by `host_statistics(HOST_CPU_LOAD_INFO)` (32-bit, wrap around).
public struct CPUTicks: Sendable, Equatable {
    public var user: UInt32
    public var system: UInt32
    public var idle: UInt32
    public var nice: UInt32

    public init(user: UInt32, system: UInt32, idle: UInt32, nice: UInt32) {
        self.user = user
        self.system = system
        self.idle = idle
        self.nice = nice
    }
}

/// Pure maths behind the hub gauges.
public enum SystemStats {
    /// Activity Monitor's "Memory Used": (app − purgeable + wired + compressed) pages × page size ÷ physical memory, clamped 0…1.
    public static func memoryUsedFraction(_ counts: VMPageCounts, physicalMemory: UInt64) -> Double {
        guard physicalMemory > 0 else { return 0 }
        let pages = counts.internalPages.subtractingReportingOverflow(counts.purgeablePages).partialValue
        let app = counts.internalPages >= counts.purgeablePages ? pages : 0
        let used = Double(app + counts.wiredPages + counts.compressorPages) * Double(counts.pageSize)
        return min(max(used / Double(physicalMemory), 0), 1)
    }

    /// GPU utilisation percent (0–100) → 0…1. nil or non-finite → nil.
    public static func gpuFraction(percent: Double?) -> Double? {
        guard let percent, percent.isFinite else { return nil }
        return min(max(percent / 100, 0), 1)
    }

    /// Busy share between two tick samples: (Δuser + Δsystem + Δnice) ÷ Δtotal. Deltas wrap at 32 bits. nil when no ticks elapsed.
    public static func cpuBusyFraction(previous: CPUTicks, current: CPUTicks) -> Double? {
        let user = UInt64(current.user &- previous.user)
        let system = UInt64(current.system &- previous.system)
        let nice = UInt64(current.nice &- previous.nice)
        let idle = UInt64(current.idle &- previous.idle)
        let total = user + system + nice + idle
        guard total > 0 else { return nil }
        return min(max(Double(user + system + nice) / Double(total), 0), 1)
    }
}
