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

/// Formatted network throughput split into numeric value and unit (`"4.2"`, `"MB/s"`).
public struct FormattedSpeed: Equatable, Sendable {
    public let value: String
    public let unit: String

    public init(value: String, unit: String) {
        self.value = value
        self.unit = unit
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

    /// Compact human-readable throughput split into value and unit (`"0"` + `"KB/s"`, `"420"` + `"B/s"`,
    /// `"180"` + `"KB/s"`, `"4.2"` + `"MB/s"`, `"142"` + `"MB/s"`, `"1.25"` + `"GB/s"`).
    public static func formatParts(_ bytesPerSec: Double) -> FormattedSpeed {
        guard bytesPerSec.isFinite, bytesPerSec >= 1 else {
            return FormattedSpeed(value: "0", unit: "KB/s")
        }
        if bytesPerSec < 999.5 {
            return FormattedSpeed(value: "\(Int(bytesPerSec.rounded()))", unit: "B/s")
        }
        if bytesPerSec < 999_500 {
            return FormattedSpeed(value: "\(Int((bytesPerSec / 1_000).rounded()))", unit: "KB/s")
        }
        if bytesPerSec < 99_950_000 {
            return FormattedSpeed(
                value: String(format: "%.1f", locale: posixLocale, bytesPerSec / 1_000_000),
                unit: "MB/s"
            )
        }
        if bytesPerSec < 999_500_000 {
            return FormattedSpeed(value: "\(Int((bytesPerSec / 1_000_000).rounded()))", unit: "MB/s")
        }
        return FormattedSpeed(
            value: String(format: "%.2f", locale: posixLocale, bytesPerSec / 1_000_000_000),
            unit: "GB/s"
        )
    }

    /// Compact human-readable throughput string (`0 KB/s`, `512 B/s`, `42 KB/s`, `12.4 MB/s`, `1.25 GB/s`).
    public static func format(_ bytesPerSec: Double) -> String {
        let parts = formatParts(bytesPerSec)
        return "\(parts.value) \(parts.unit)"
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
