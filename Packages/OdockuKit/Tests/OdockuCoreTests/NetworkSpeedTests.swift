import Foundation
import Testing

@testable import OdockuCore

@Suite struct NetworkSpeedTests {
    @Test func rateComputesBytesPerSecond() {
        let prev = NetworkCounters(rxBytes: 1_000, txBytes: 500)
        let curr = NetworkCounters(rxBytes: 11_000, txBytes: 3_000)
        let speed = NetworkSpeed.rate(previous: prev, current: curr, elapsed: 2.0)
        #expect(speed == NetworkSpeed(downloadBytesPerSec: 5_000, uploadBytesPerSec: 1_250))
    }

    @Test func rateRejectsNonPositiveOrNonFiniteElapsed() {
        let prev = NetworkCounters(rxBytes: 0, txBytes: 0)
        let curr = NetworkCounters(rxBytes: 1_000, txBytes: 1_000)
        #expect(NetworkSpeed.rate(previous: prev, current: curr, elapsed: 0) == nil)
        #expect(NetworkSpeed.rate(previous: prev, current: curr, elapsed: -1) == nil)
        #expect(NetworkSpeed.rate(previous: prev, current: curr, elapsed: .nan) == nil)
        #expect(NetworkSpeed.rate(previous: prev, current: curr, elapsed: .infinity) == nil)
    }

    @Test func rateGuardsCounterResetOrWrap() {
        let prev = NetworkCounters(rxBytes: 5_000, txBytes: 10_000)
        let curr = NetworkCounters(rxBytes: 200, txBytes: 12_000)
        let speed = NetworkSpeed.rate(previous: prev, current: curr, elapsed: 1.0)
        #expect(speed == NetworkSpeed(downloadBytesPerSec: 0, uploadBytesPerSec: 2_000))
    }

    @Test func countedInterfacesMatchPhysicalOnly() {
        for name in ["en0", "en1", "en12", "pdp_ip0", "pdp_ip1"] {
            #expect(NetworkSpeed.isCountedInterface(name), "expected \(name) to be counted")
        }
        for name in ["lo0", "utun0", "utun4", "awdl0", "llw0", "bridge0", "ap1", "anpi0", "gif0", "stf0", "en", ""] {
            #expect(!NetworkSpeed.isCountedInterface(name), "expected \(name) to be ignored")
        }
    }

    @Test func formatPartsSplitsValueAndUnit() {
        #expect(NetworkSpeed.formatParts(-10) == FormattedSpeed(value: "0", unit: "KB/s"))
        #expect(NetworkSpeed.formatParts(.nan) == FormattedSpeed(value: "0", unit: "KB/s"))
        #expect(NetworkSpeed.formatParts(.infinity) == FormattedSpeed(value: "0", unit: "KB/s"))
        #expect(NetworkSpeed.formatParts(0) == FormattedSpeed(value: "0", unit: "KB/s"))
        #expect(NetworkSpeed.formatParts(420) == FormattedSpeed(value: "420", unit: "B/s"))
        #expect(NetworkSpeed.formatParts(180_000) == FormattedSpeed(value: "180", unit: "KB/s"))
        #expect(NetworkSpeed.formatParts(4_200_000) == FormattedSpeed(value: "4.2", unit: "MB/s"))
        #expect(NetworkSpeed.formatParts(142_000_000) == FormattedSpeed(value: "142", unit: "MB/s"))
        #expect(NetworkSpeed.formatParts(1_250_000_000) == FormattedSpeed(value: "1.25", unit: "GB/s"))
    }

    @Test func formatCoversAllUnits() {
        #expect(NetworkSpeed.format(-10) == "0 KB/s")
        #expect(NetworkSpeed.format(.nan) == "0 KB/s")
        #expect(NetworkSpeed.format(.infinity) == "0 KB/s")
        #expect(NetworkSpeed.format(0) == "0 KB/s")
        #expect(NetworkSpeed.format(0.4) == "0 KB/s")
        #expect(NetworkSpeed.format(1) == "1 B/s")
        #expect(NetworkSpeed.format(512) == "512 B/s")
        #expect(NetworkSpeed.format(999) == "999 B/s")
        #expect(NetworkSpeed.format(1_000) == "1 KB/s")
        #expect(NetworkSpeed.format(42_300) == "42 KB/s")
        #expect(NetworkSpeed.format(999_000) == "999 KB/s")
        #expect(NetworkSpeed.format(1_000_000) == "1.0 MB/s")
        #expect(NetworkSpeed.format(12_400_000) == "12.4 MB/s")
        #expect(NetworkSpeed.format(99_900_000) == "99.9 MB/s")
        #expect(NetworkSpeed.format(100_000_000) == "100 MB/s")
        #expect(NetworkSpeed.format(520_000_000) == "520 MB/s")
        #expect(NetworkSpeed.format(1_000_000_000) == "1.00 GB/s")
        #expect(NetworkSpeed.format(2_500_000_000) == "2.50 GB/s")
    }

    @Test func loadEnabledDefaultsToTrue() {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(NetworkSpeed.loadEnabled(from: defaults) == true)
        defaults.set(false, forKey: SettingsKey.showHubNetworkSpeed)
        #expect(NetworkSpeed.loadEnabled(from: defaults) == false)
        defaults.set(true, forKey: SettingsKey.showHubNetworkSpeed)
        #expect(NetworkSpeed.loadEnabled(from: defaults) == true)
    }
}
