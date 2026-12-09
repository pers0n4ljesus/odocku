import Testing
@testable import OdockuCore

struct SpotlightAppsShortcutTests {
    @Test func missingEntryFallsBackToCommandSpace() {
        #expect(SpotlightAppsShortcut.spotlight(in: []) == KeyCombo(keyCode: 49, modifiers: .command))
    }

    @Test func customShortcutIsUsed() {
        let custom = KeyCombo(keyCode: 49, modifiers: [.control, .command])
        let list = [SystemShortcut(id: 64, combo: custom, enabled: true)]
        #expect(SpotlightAppsShortcut.spotlight(in: list) == custom)
    }

    @Test func disabledShortcutGivesNil() {
        let list = [SystemShortcut(id: 64, combo: KeyCombo(keyCode: 49, modifiers: .command), enabled: false)]
        #expect(SpotlightAppsShortcut.spotlight(in: list) == nil)
    }

    @Test func appsViewIsCommandOne() {
        #expect(SpotlightAppsShortcut.appsView == KeyCombo(keyCode: 18, modifiers: .command))
    }
}
