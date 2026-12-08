import Foundation
import Testing

@testable import OdockuCore

struct KeyComboTests {
    @Test func displayStrings() {
        #expect(KeyCombo.default.displayString == "⌥ Space")
        #expect(KeyCombo(keyCode: 40, modifiers: [.command, .option, .control]).displayString == "⌃⌥⌘ K")
        #expect(KeyCombo(keyCode: 0, modifiers: [.command, .shift]).displayString == "⇧⌘ A")
        #expect(KeyCombo(keyCode: 122, modifiers: []).displayString == "F1")
    }

    @Test func validity() {
        #expect(KeyCombo.default.isValid)
        #expect(KeyCombo(keyCode: 122, modifiers: []).isValid)
        #expect(!KeyCombo(keyCode: 0, modifiers: []).isValid)
        #expect(!KeyCombo(keyCode: 0, modifiers: .shift).isValid)
        #expect(KeyCombo(keyCode: 0, modifiers: [.shift, .command]).isValid)
        #expect(!KeyCombo(keyCode: 9999, modifiers: .command).isValid)
    }

    @Test func codableRoundTrip() throws {
        let combo = KeyCombo(keyCode: 40, modifiers: [.command, .control])
        let back = try JSONDecoder().decode(KeyCombo.self, from: JSONEncoder().encode(combo))
        #expect(back == combo)
    }

    @Test func storePersistence() throws {
        let suite = "odocku.test.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(ShortcutStore.load(from: defaults) == .default)
        let combo = KeyCombo(keyCode: 40, modifiers: .command)
        ShortcutStore.save(combo, to: defaults)
        #expect(ShortcutStore.load(from: defaults) == combo)
        ShortcutStore.save(nil, to: defaults)
        #expect(ShortcutStore.load(from: defaults) == nil)
    }
}
