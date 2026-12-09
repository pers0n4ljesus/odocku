import Foundation
import Testing

@testable import OdockuCore

@Suite struct SystemStatsTests {
    private func counts(app: UInt64, purgeable: UInt64 = 0, wired: UInt64 = 0, compressed: UInt64 = 0) -> VMPageCounts {
        VMPageCounts(internalPages: app, purgeablePages: purgeable, wiredPages: wired, compressorPages: compressed, pageSize: 16384)
    }

    @Test func typicalMemory() {
        // (400 − 100 + 150 + 50) = 500 pages of 1000 total.
        let f = SystemStats.memoryUsedFraction(counts(app: 400, purgeable: 100, wired: 150, compressed: 50), physicalMemory: 1000 * 16384)
        #expect(abs(f - 0.5) < 1e-9)
    }

    @Test func memoryClampsToOne() {
        #expect(SystemStats.memoryUsedFraction(counts(app: 5000), physicalMemory: 1000 * 16384) == 1)
    }

    @Test func purgeableLargerThanAppDoesNotUnderflow() {
        let f = SystemStats.memoryUsedFraction(counts(app: 10, purgeable: 50, wired: 100), physicalMemory: 1000 * 16384)
        #expect(abs(f - 0.1) < 1e-9)
    }

    @Test func zeroPhysicalMemory() {
        #expect(SystemStats.memoryUsedFraction(counts(app: 10), physicalMemory: 0) == 0)
    }

    @Test func gpuFraction() {
        #expect(SystemStats.gpuFraction(percent: 75) == 0.75)
        #expect(SystemStats.gpuFraction(percent: 150) == 1)
        #expect(SystemStats.gpuFraction(percent: -5) == 0)
        #expect(SystemStats.gpuFraction(percent: nil) == nil)
        #expect(SystemStats.gpuFraction(percent: .nan) == nil)
    }

    @Test func cpuBusyFraction() {
        let a = CPUTicks(user: 100, system: 50, idle: 800, nice: 50)
        let b = CPUTicks(user: 130, system: 60, idle: 880, nice: 50)
        // busy 40 of 120 ticks
        #expect(abs(SystemStats.cpuBusyFraction(previous: a, current: b)! - 40.0 / 120.0) < 1e-9)
    }

    @Test func cpuBusyFractionZeroDeltaIsNil() {
        let a = CPUTicks(user: 1, system: 2, idle: 3, nice: 4)
        #expect(SystemStats.cpuBusyFraction(previous: a, current: a) == nil)
    }

    @Test func cpuBusyFractionHandlesCounterWrap() {
        let a = CPUTicks(user: UInt32.max - 9, system: 0, idle: 0, nice: 0)
        let b = CPUTicks(user: 10, system: 0, idle: 20, nice: 0)  // user Δ 20 (wrapped), idle Δ 20
        #expect(SystemStats.cpuBusyFraction(previous: a, current: b) == 0.5)
    }
}

@Suite struct HubStatsStyleTests {
    @Test func loadFallsBackToFluid() {
        let d = UserDefaults(suiteName: "HubStatsStyleTests")!
        d.removePersistentDomain(forName: "HubStatsStyleTests")
        #expect(HubStatsStyle.load(from: d) == .fluid)
        d.set("bogus", forKey: SettingsKey.hubStatsStyle)
        #expect(HubStatsStyle.load(from: d) == .fluid)
        d.set("text", forKey: SettingsKey.hubStatsStyle)
        #expect(HubStatsStyle.load(from: d) == .text)
    }
}
