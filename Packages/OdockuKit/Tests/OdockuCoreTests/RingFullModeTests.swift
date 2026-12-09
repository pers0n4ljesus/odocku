import Foundation
import Testing

@testable import OdockuCore

@Suite("RingFullMode")
struct RingFullModeTests {
    private func defaults(_ value: String?) -> UserDefaults {
        let d = UserDefaults(suiteName: UUID().uuidString)!
        if let value { d.set(value, forKey: SettingsKey.ringFullMode) }
        return d
    }

    @Test func defaultsToSecondRing() { #expect(RingFullMode.load(defaults: defaults(nil)) == .secondRing) }
    @Test func readsPages() { #expect(RingFullMode.load(defaults: defaults("pages")) == .pages) }
    @Test func unknownFallsBack() { #expect(RingFullMode.load(defaults: defaults("bogus")) == .secondRing) }
}
