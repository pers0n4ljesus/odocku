import Foundation
import Testing

@testable import OdockuCore

struct MouseTriggerPolicyTests {
    let policy = MouseTriggerPolicy(enabledButtons: [2], disabledBundleIDs: ["com.example.game"])

    @Test func middleTriggers() {
        #expect(policy.shouldTrigger(button: 2, frontmostBundleID: "com.apple.finder"))
    }

    @Test func otherButtonsDoNot() {
        for b: Int64 in [0, 1, 3] { #expect(!policy.shouldTrigger(button: b, frontmostBundleID: nil)) }
    }

    @Test func disabledAppBlocks() {
        #expect(!policy.shouldTrigger(button: 2, frontmostBundleID: "com.example.game"))
    }

    @Test func nilFrontmostTriggers() {
        #expect(policy.shouldTrigger(button: 2, frontmostBundleID: nil))
    }

    @Test func settingOffNeverTriggers() {
        let suite = UserDefaults(suiteName: "MouseTriggerPolicyTests.off")!
        suite.removePersistentDomain(forName: "MouseTriggerPolicyTests.off")
        suite.set(false, forKey: SettingsKey.middleClickTrigger)
        let p = MouseTriggerPolicy(defaults: suite)
        #expect(p.enabledButtons.isEmpty)
        #expect(!p.shouldTrigger(button: 2, frontmostBundleID: nil))
    }

    @Test func defaultsOnWithDisabledApps() {
        let suite = UserDefaults(suiteName: "MouseTriggerPolicyTests.def")!
        suite.removePersistentDomain(forName: "MouseTriggerPolicyTests.def")
        suite.set(["a.b"], forKey: SettingsKey.disabledApps)
        let p = MouseTriggerPolicy(defaults: suite)
        #expect(p.enabledButtons == [2])
        #expect(p.disabledBundleIDs == ["a.b"])
    }

    private func suite() -> UserDefaults {
        let name = "MouseTriggerPolicyTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    @Test func otherButtonAddsItsNumber() {
        let d = suite()
        d.set(OtherMouseButton.button4.rawValue, forKey: SettingsKey.otherMouseButton)
        #expect(MouseTriggerPolicy(defaults: d).enabledButtons == [2, 3])
        d.set(OtherMouseButton.button5.rawValue, forKey: SettingsKey.otherMouseButton)
        #expect(MouseTriggerPolicy(defaults: d).enabledButtons == [2, 4])
    }

    @Test func otherButtonWorksWithMiddleOff() {
        let d = suite()
        d.set(false, forKey: SettingsKey.middleClickTrigger)
        d.set(OtherMouseButton.button5.rawValue, forKey: SettingsKey.otherMouseButton)
        #expect(MouseTriggerPolicy(defaults: d).enabledButtons == [4])
    }

    @Test func otherButtonNoneByDefault() {
        #expect(OtherMouseButton.load(from: suite()) == .none)
        #expect(OtherMouseButton.none.cgButtonNumber == nil)
    }
}
