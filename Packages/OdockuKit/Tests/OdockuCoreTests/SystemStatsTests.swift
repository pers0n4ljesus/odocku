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
}
