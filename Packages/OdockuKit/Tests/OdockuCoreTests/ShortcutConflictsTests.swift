import Testing

@testable import OdockuCore

struct ShortcutConflictsTests {
    let cmdSpace = KeyCombo(keyCode: 49, modifiers: .command)

    @Test func spotlightFromDefaults() {
        #expect(ShortcutConflicts.owner(of: cmdSpace, in: []) == "Spotlight")
    }

    @Test func spotlightFromSystemList() {
        let list = [SystemShortcut(id: 64, combo: cmdSpace, enabled: true)]
        #expect(ShortcutConflicts.owner(of: cmdSpace, in: list) == "Spotlight")
    }

    @Test func disabledEntryIsFree() {
        let list = [SystemShortcut(id: 64, combo: cmdSpace, enabled: false)]
        #expect(ShortcutConflicts.owner(of: cmdSpace, in: list) == nil)
    }

    @Test func ourDefaultIsFree() {
        #expect(ShortcutConflicts.owner(of: .default, in: ShortcutConflicts.defaults) == nil)
    }

    @Test func missionControlAndUnknown() {
        let combo = KeyCombo(keyCode: 126, modifiers: .control)
        #expect(ShortcutConflicts.owner(of: combo, in: [SystemShortcut(id: 32, combo: combo, enabled: true)]) == "Mission Control")
        #expect(ShortcutConflicts.owner(of: combo, in: [SystemShortcut(id: 999, combo: combo, enabled: true)]) == "a macOS shortcut")
        #expect(ShortcutConflicts.owner(of: combo, in: [SystemShortcut(id: nil, combo: combo, enabled: true)]) == "a macOS shortcut")
    }
}
