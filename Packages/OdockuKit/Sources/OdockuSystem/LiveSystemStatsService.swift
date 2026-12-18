import Darwin
import Foundation
import IOKit
import OdockuCore

/// Memory via `host_statistics64`; GPU via IOKit's `IOAccelerator` → `PerformanceStatistics`.
/// NOTE: those IOKit keys ("Device Utilization %", fallback "GPU Activity(%)") are undocumented and may change;
/// when missing, `gpuBusyFraction()` returns nil and the gauge shows empty.
public struct LiveSystemStatsService: SystemStatsService {
    public init() {}

    public func memoryUsedFraction() -> Double? {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }
        let counts = VMPageCounts(
            internalPages: UInt64(stats.internal_page_count), purgeablePages: UInt64(stats.purgeable_count),
            wiredPages: UInt64(stats.wire_count), compressorPages: UInt64(stats.compressor_page_count),
            pageSize: UInt64(getpagesize()))
        return SystemStats.memoryUsedFraction(counts, physicalMemory: ProcessInfo.processInfo.physicalMemory)
    }

    public func cpuTicks() -> CPUTicks? {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }
        // cpu_ticks order: CPU_STATE_USER, SYSTEM, IDLE, NICE.
        let t = info.cpu_ticks
        return CPUTicks(user: t.0, system: t.1, idle: t.2, nice: t.3)
    }

    public func gpuBusyFraction() -> Double? {
        var iterator: io_iterator_t = 0
        guard
            IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOAccelerator"), &iterator)
                == KERN_SUCCESS
        else { return nil }
        defer { IOObjectRelease(iterator) }
        var best: Double?
        while case let service = IOIteratorNext(iterator), service != 0 {
            defer { IOObjectRelease(service) }
            guard
                let stats = IORegistryEntryCreateCFProperty(
                    service, "PerformanceStatistics" as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? [String: Any]
            else { continue }
            let value = (stats["Device Utilization %"] ?? stats["GPU Activity(%)"]) as? NSNumber
            if let percent = SystemStats.gpuFraction(percent: value?.doubleValue) { best = max(best ?? 0, percent) }
        }
        return best
    }

    public func networkCounters() -> NetworkCounters? {
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, let first = head else { return nil }
        defer { freeifaddrs(first) }
        var rx: UInt64 = 0
        var tx: UInt64 = 0
        var found = false
        var cursor: UnsafeMutablePointer<ifaddrs>? = first
        while let pointer = cursor {
            defer { cursor = pointer.pointee.ifa_next }
            let ifa = pointer.pointee
            let flags = ifa.ifa_flags
            guard (flags & UInt32(IFF_UP)) != 0,
                (flags & UInt32(IFF_LOOPBACK)) == 0,
                let addr = ifa.ifa_addr, addr.pointee.sa_family == UInt8(AF_LINK),
                let dataPtr = ifa.ifa_data,
                let namePtr = ifa.ifa_name
            else { continue }
            guard NetworkSpeed.isCountedInterface(String(cString: namePtr)) else { continue }
            let data = dataPtr.assumingMemoryBound(to: if_data.self).pointee
            rx &+= UInt64(data.ifi_ibytes)
            tx &+= UInt64(data.ifi_obytes)
            found = true
        }
        return found ? NetworkCounters(rxBytes: rx, txBytes: tx) : nil
    }
}
