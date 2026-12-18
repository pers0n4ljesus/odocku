import Foundation

/// Cumulative interface byte counters across counted network interfaces.
public struct NetworkCounters: Equatable, Sendable {
    public let rxBytes: UInt64
    public let txBytes: UInt64

    public init(rxBytes: UInt64, txBytes: UInt64) {
        self.rxBytes = rxBytes
        self.txBytes = txBytes
    }
}

/// Instantaneous network throughput (bytes per second) for the hub monitor.
public struct NetworkSpeed: Equatable, Sendable {
    public let downloadBytesPerSec: Double
    public let uploadBytesPerSec: Double

    public init(downloadBytesPerSec: Double, uploadBytesPerSec: Double) {
        self.downloadBytesPerSec = downloadBytesPerSec
        self.uploadBytesPerSec = uploadBytesPerSec
    }

    /// Bytes/sec between two counter samples separated by `elapsed` seconds. Returns nil unless `elapsed > 0`.
    /// Guards against counter resets or 32-bit wrap-around by clamping a regressed counter to 0.
    public static func rate(previous: NetworkCounters, current: NetworkCounters, elapsed: Double) -> NetworkSpeed? {
        guard elapsed.isFinite, elapsed > 0 else { return nil }
        let rxDelta = current.rxBytes >= previous.rxBytes ? Double(current.rxBytes - previous.rxBytes) : 0
        let txDelta = current.txBytes >= previous.txBytes ? Double(current.txBytes - previous.txBytes) : 0
        return NetworkSpeed(downloadBytesPerSec: rxDelta / elapsed, uploadBytesPerSec: txDelta / elapsed)
    }

    /// True for physical/active user network interfaces (`en*`, `pdp_ip*`); false for loopback, VPN tunnels,
    /// AirDrop/peer-to-peer, bridges, and other virtual/duplicate interfaces.
    public static func isCountedInterface(_ name: String) -> Bool {
        matchesPrefix(name, "en") || matchesPrefix(name, "pdp_ip")
    }

    /// Compact human-readable throughput string (`0 KB/s`, `512 B/s`, `42 KB/s`, `12.4 MB/s`, `1.25 GB/s`).
    public static func format(_ bytesPerSec: Double) -> String {
        guard bytesPerSec.isFinite, bytesPerSec >= 1 else { return "0 KB/s" }
        if bytesPerSec < 999.5 {
            return "\(Int(bytesPerSec.rounded())) B/s"
        }
        if bytesPerSec < 999_500 {
            return "\(Int((bytesPerSec / 1_000).rounded())) KB/s"
        }
        if bytesPerSec < 99_950_000 {
            return String(format: "%.1f MB/s", locale: posixLocale, bytesPerSec / 1_000_000)
        }
        if bytesPerSec < 999_500_000 {
            return "\(Int((bytesPerSec / 1_000_000).rounded())) MB/s"
        }
        return String(format: "%.2f GB/s", locale: posixLocale, bytesPerSec / 1_000_000_000)
    }

    /// Reads `SettingsKey.showHubNetworkSpeed`; missing → `true`.
    public static func loadEnabled(from defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: SettingsKey.showHubNetworkSpeed) as? Bool ?? true
    }

    private static let posixLocale = Locale(identifier: "en_US_POSIX")

    private static func matchesPrefix(_ name: String, _ prefix: String) -> Bool {
        guard name.hasPrefix(prefix) else { return false }
        let suffix = name.dropFirst(prefix.count)
        return !suffix.isEmpty && suffix.allSatisfy { $0.isASCII && $0.isNumber }
    }
}
