import Foundation
import Testing

@testable import OdockuCore

struct ShortcutBehaviourTests {
    private func suite() -> UserDefaults {
        let name = "ShortcutBehaviourTests.\(UUID().uuidString)"  // unique: tests run in parallel
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    @Test func missingIsToggle() { #expect(ShortcutBehaviour.load(from: suite()) == .toggle) }

    @Test func validValueLoads() {
        let d = suite()
        d.set("holdToPeek", forKey: SettingsKey.shortcutBehaviour)
        #expect(ShortcutBehaviour.load(from: d) == .holdToPeek)
    }

    @Test func garbageIsToggle() {
        let d = suite()
        d.set("nonsense", forKey: SettingsKey.shortcutBehaviour)
        #expect(ShortcutBehaviour.load(from: d) == .toggle)
    }
}
