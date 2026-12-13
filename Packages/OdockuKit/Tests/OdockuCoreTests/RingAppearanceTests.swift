import Foundation
import Testing

@testable import OdockuCore

@Suite("RingAppearance")
struct RingAppearanceTests {
    private func freshDefaults() -> UserDefaults { freshSuite().defaults }

    private func freshSuite() -> (defaults: UserDefaults, name: String) {
        let name = "RingAppearanceTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return (defaults, name)
    }

    /// Only what the suite stores itself: other tests register app-wide defaults in the same process.
    private func stored(_ key: String, in suite: (defaults: UserDefaults, name: String)) -> Any? {
        suite.defaults.persistentDomain(forName: suite.name)?[key]
    }

    @Test func defaultsAreGlassFadeAndDim() {
        let look = RingAppearance.load(from: freshDefaults())
        #expect(look == RingAppearance(background: .glass, glassAnimation: .fade, dimsDesktop: true))
        #expect(look.platterFades)
    }

    @Test func readsStoredChoices() {
        let defaults = freshDefaults()
        defaults.set("solid", forKey: SettingsKey.ringBackground)
        defaults.set("grow", forKey: SettingsKey.glassAnimation)
        defaults.set(false, forKey: SettingsKey.dimDesktop)
        #expect(
            RingAppearance.load(from: defaults)
                == RingAppearance(background: .solid, glassAnimation: .grow, dimsDesktop: false))
    }

    @Test func unknownValuesFallBack() {
        let defaults = freshDefaults()
        defaults.set("chrome", forKey: SettingsKey.ringBackground)
        #expect(RingAppearance.load(from: defaults).background == .glass)
        defaults.set("none", forKey: SettingsKey.ringBackground)  // removed 2026-12-13
        #expect(RingAppearance.load(from: defaults).background == .glass)
    }

    @Test func onlyGlassWithFadeFadesThePlatter() {
        #expect(!RingAppearance(background: .glass, glassAnimation: .grow).platterFades)
        #expect(!RingAppearance(background: .solid, glassAnimation: .fade).platterFades)
    }

    @Test func legacyOffBecomesSolidOnce() {
        let suite = freshSuite()
        suite.defaults.set(false, forKey: SettingsKey.legacyLiquidGlassRing)
        RingAppearance.migrateLegacySetting(in: suite.defaults, domain: suite.name)
        #expect(stored(SettingsKey.ringBackground, in: suite) as? String == "solid")
        #expect(stored(SettingsKey.legacyLiquidGlassRing, in: suite) == nil)
    }

    @Test func legacyNeverOverridesANewChoice() {
        let suite = freshSuite()
        suite.defaults.set(false, forKey: SettingsKey.legacyLiquidGlassRing)
        suite.defaults.set("glass", forKey: SettingsKey.ringBackground)
        RingAppearance.migrateLegacySetting(in: suite.defaults, domain: suite.name)
        #expect(stored(SettingsKey.ringBackground, in: suite) as? String == "glass")
    }

    @Test func noLegacyValueChangesNothing() {
        let suite = freshSuite()
        RingAppearance.migrateLegacySetting(in: suite.defaults, domain: suite.name)
        #expect(stored(SettingsKey.ringBackground, in: suite) == nil)
    }
}
