import Foundation
import Testing

@testable import OdockuCore

struct SettingKeyTests {
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let suite = "app.odocku.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        body(defaults)
    }

    @Test func unsetReturnsDefault() {
        withDefaults { #expect($0.value(.closeAfterOpeningApp) == true) }
    }

    @Test func storedValueWins() {
        withDefaults {
            $0.set(false, for: .closeAfterOpeningApp)
            #expect($0.value(.closeAfterOpeningApp) == false)
        }
    }

    @Test func wrongTypedValueFallsBackToDefault() {
        withDefaults {
            $0.set("nope", forKey: SettingKey.closeAfterOpeningApp.name)
            #expect($0.value(.closeAfterOpeningApp) == true)
        }
    }

    @Test func keyNameIsStable() {
        #expect(SettingKey.closeAfterOpeningApp.name == "closeAfterOpeningApp")
    }
}
