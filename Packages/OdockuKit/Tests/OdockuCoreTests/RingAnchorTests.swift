import Foundation
import Testing

@testable import OdockuCore

struct RingAnchorTests {
    private func suite() -> UserDefaults {
        let name = "RingAnchorTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    @Test func missingIsPointer() { #expect(RingAnchor.load(from: suite()) == .pointer) }

    @Test func validValueLoads() {
        let d = suite()
        d.set("screenCentre", forKey: SettingsKey.ringAnchor)
        #expect(RingAnchor.load(from: d) == .screenCentre)
    }

    @Test func garbageIsPointer() {
        let d = suite()
        d.set("fixed", forKey: SettingsKey.ringAnchor)
        #expect(RingAnchor.load(from: d) == .pointer)
    }
}
