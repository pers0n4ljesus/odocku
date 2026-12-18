import Foundation
import Testing

@testable import OdockuCore

@Suite("StackExplorerShortcuts")
struct StackExplorerShortcutsTests {
    private func makeDefaults() -> (defaults: UserDefaults, cleanup: () -> Void) {
        let suite = "com.odocku.tests.StackExplorerShortcuts.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return (defaults, { defaults.removePersistentDomain(forName: suite) })
    }

    @Test func defaultCombosMatchFinderConventions() {
        #expect(StackExplorerShortcuts.defaultCombo(for: .back) == KeyCombo(keyCode: 33, modifiers: .command))
        #expect(StackExplorerShortcuts.defaultCombo(for: .forward) == KeyCombo(keyCode: 30, modifiers: .command))
        #expect(StackExplorerShortcuts.defaultCombo(for: .zoomIn) == KeyCombo(keyCode: 24, modifiers: .command))
        #expect(StackExplorerShortcuts.defaultCombo(for: .zoomOut) == KeyCombo(keyCode: 27, modifiers: .command))
    }

    @Test func saveLoadAndResetShortcutRoundTrip() {
        let (defaults, cleanup) = makeDefaults()
        defer { cleanup() }

        for kind in StackExplorerShortcutKind.allCases {
            #expect(StackExplorerShortcuts.load(kind, from: defaults) == StackExplorerShortcuts.defaultCombo(for: kind))
        }

        let custom = KeyCombo(keyCode: 123, modifiers: [.command, .option])
        StackExplorerShortcuts.save(custom, for: .back, to: defaults)
        #expect(StackExplorerShortcuts.load(.back, from: defaults) == custom)
        #expect(StackExplorerShortcuts.matches(.back, keyCode: 123, modifiers: [.command, .option], from: defaults))
        #expect(!StackExplorerShortcuts.matches(.back, keyCode: 33, modifiers: .command, from: defaults))

        StackExplorerShortcuts.save(nil, for: .back, to: defaults)
        #expect(StackExplorerShortcuts.load(.back, from: defaults) == StackExplorerShortcuts.defaultCombo(for: .back))
        #expect(StackExplorerShortcuts.matches(.back, keyCode: 33, modifiers: .command, from: defaults))
    }

    @Test func clampedIconSizeAndPersistence() {
        let (defaults, cleanup) = makeDefaults()
        defer { cleanup() }

        #expect(StackExplorerShortcuts.loadIconSize(from: defaults) == 48)
        #expect(StackExplorerShortcuts.clampedIconSize(10) == 32)
        #expect(StackExplorerShortcuts.clampedIconSize(200) == 112)
        #expect(StackExplorerShortcuts.clampedIconSize(.nan) == 48)
        #expect(StackExplorerShortcuts.clampedIconSize(64) == 64)

        StackExplorerShortcuts.saveIconSize(200, to: defaults)
        #expect(StackExplorerShortcuts.loadIconSize(from: defaults) == 112)

        StackExplorerShortcuts.saveIconSize(20, to: defaults)
        #expect(StackExplorerShortcuts.loadIconSize(from: defaults) == 32)
    }

    @Test func cellSizeScalesWithIconSize() {
        let defaultCell = StackExplorerShortcuts.cellSize(forIconSize: 48)
        #expect(defaultCell.width == 92)
        #expect(defaultCell.height == 88)

        let smallCell = StackExplorerShortcuts.cellSize(forIconSize: 16)
        #expect(smallCell.width == 76)
        #expect(smallCell.height == 72)

        let largeCell = StackExplorerShortcuts.cellSize(forIconSize: 140)
        #expect(largeCell.width == 156)
        #expect(largeCell.height == 152)
    }
}
