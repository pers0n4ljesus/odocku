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
}
