import Testing
@testable import OdockuCore

struct DockOptionsTests {
    @Test func minimizeEffectParsesKnownAndFallsBackToGenie() {
        #expect(MinimizeEffect(prefValue: "scale") == .scale)
        #expect(MinimizeEffect(prefValue: "genie") == .genie)
        #expect(MinimizeEffect(prefValue: "suck") == .genie)
        #expect(MinimizeEffect(prefValue: nil) == .genie)
    }

    @Test func titleBarReadsSystemSettingsValues() {
        #expect(TitleBarDoubleClick(action: "Fill", legacyMiniaturize: nil) == .fill)
        #expect(TitleBarDoubleClick(action: "Maximize", legacyMiniaturize: nil) == .zoom)
        #expect(TitleBarDoubleClick(action: "Minimize", legacyMiniaturize: nil) == .minimize)
        #expect(TitleBarDoubleClick(action: "None", legacyMiniaturize: nil) == .nothing)
    }

    @Test func titleBarFallsBackToLegacyKeyThenDefault() {
        #expect(TitleBarDoubleClick(action: nil, legacyMiniaturize: true) == .minimize)
        #expect(TitleBarDoubleClick(action: "Bogus", legacyMiniaturize: false) == .fill)
        #expect(TitleBarDoubleClick(action: nil, legacyMiniaturize: nil) == .fill)
    }

    @Test func legacyKeyMirrorsMinimizeOnly() {
        #expect(TitleBarDoubleClick.minimize.legacyMiniaturize)
        #expect(!TitleBarDoubleClick.zoom.legacyMiniaturize)
    }

    @Test func noChangeMeansNoWriteAndNoRestart() {
        let c = DockOptions.changes(from: DockOptions(), to: DockOptions())
        #expect(c.isEmpty)
        #expect(!c.restartDock)
    }

    @Test func titleBarChangeAloneSkipsDockRestart() {
        let c = DockOptions.changes(from: DockOptions(), to: DockOptions(titleBarDoubleClick: .minimize))
        #expect(c.titleBarDoubleClick == .minimize)
        #expect(!c.restartDock)
        #expect(!c.isEmpty)
    }

    @Test func dockKeysChangeRestartsOnceWithOnlyChangedValues() {
        let live = DockOptions(minimizeEffect: .genie, showRecents: false)
        let c = DockOptions.changes(from: live, to: DockOptions(minimizeEffect: .scale, showRecents: false))
        #expect(c == .init(minimizeEffect: .scale, titleBarDoubleClick: nil, showRecents: nil))
        #expect(c.restartDock)
    }

    @Test func minimizeToApplicationChangeRestartsDock() {
        let c = DockOptions.changes(from: DockOptions(), to: DockOptions(minimizeToApplication: true))
        #expect(c == .init(minimizeEffect: nil, titleBarDoubleClick: nil, showRecents: nil, minimizeToApplication: true))
        #expect(c.restartDock)
        #expect(!c.isEmpty)
    }

    @Test func minimizeToApplicationDefaultsOff() {
        #expect(!DockOptions().minimizeToApplication)
    }
}
