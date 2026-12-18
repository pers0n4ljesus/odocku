import Foundation
import Testing

@testable import OdockuCore

@Suite("CustomFolder")
struct CustomFolderTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let name = "odocku.customfolder.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return (defaults, name)
    }

    private func folder(
        _ name: String, path: String? = nil, symbol: String = CustomFolder.defaultSymbol, tint: FolderTint = .none
    )
        -> CustomFolder
    {
        CustomFolder(path: path ?? "/Users/test/\(name)", name: name, symbolName: symbol, tint: tint)
    }

    @Test func displayNameFallsBackToLastPathComponent() {
        let named = CustomFolder(path: "/Users/test/Projects", name: "  Work  ")
        let unnamed = CustomFolder(path: "/Users/test/Projects", name: "   ")
        #expect(named.displayName == "Work")
        #expect(unnamed.displayName == "Projects")
    }

    @Test func abbreviatedPathShortensHome() {
        let home = "/Users/test"
        #expect(CustomFolder(path: "/Users/test/Work/Code").abbreviatedPath(home: home) == "~/Work/Code")
        #expect(CustomFolder(path: "/Users/test").abbreviatedPath(home: home) == "~")
        #expect(CustomFolder(path: "/Volumes/Media").abbreviatedPath(home: home) == "/Volumes/Media")
    }

    @Test func curatedSymbolsAreDistinctAndNonEmpty() {
        #expect(CustomFolder.curatedSymbols.count >= 20)
        #expect(Set(CustomFolder.curatedSymbols).count == CustomFolder.curatedSymbols.count)
        #expect(CustomFolder.curatedSymbols.contains(CustomFolder.defaultSymbol))
    }

    @Test func tintDisplayNames() {
        #expect(FolderTint.none.displayName == "Default")
        #expect(FolderTint.blue.displayName == "Blue")
        #expect(FolderTint.indigo.displayName == "Indigo")
    }

    @Test func storeRoundTripPersistence() {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }

        #expect(CustomFolderStore.load(from: defaults).isEmpty)

        let list = [
            folder("Projects", symbol: "terminal.fill", tint: .blue),
            folder("Designs", symbol: "paintbrush.fill", tint: .purple),
        ]
        CustomFolderStore.save(list, to: defaults)
        #expect(CustomFolderStore.load(from: defaults) == list)
    }

    @Test func addingEnforcesMaxCountAndDeduplicatesStandardizedPaths() {
        var list: [CustomFolder] = []
        for i in 1...7 {
            list = CustomFolderStore.adding(folder("Folder\(i)"), to: list)
        }
        #expect(list.count == CustomFolder.maxCount)
        #expect(list.map(\.displayName) == ["Folder1", "Folder2", "Folder3", "Folder4", "Folder5"])

        // Trailing slash / relative component resolves to the same standardized path.
        let base = [folder("Code", path: "/Users/test/Code")]
        let dupTrailing = CustomFolder(path: "/Users/test/Code/", name: "Other")
        let dupRelative = CustomFolder(path: "/Users/test/Sub/../Code", name: "Other2")
        #expect(CustomFolderStore.adding(dupTrailing, to: base).count == 1)
        #expect(CustomFolderStore.adding(dupRelative, to: base).count == 1)
    }

    @Test func removeUpdateAndMoveHelpers() {
        let a = folder("A")
        let b = folder("B")
        let c = folder("C")
        let list = [a, b, c]

        var editedB = b
        editedB.name = "Beta"
        editedB.symbolName = "star.fill"
        editedB.tint = .orange
        let updated = CustomFolderStore.updating(editedB, in: list)
        #expect(updated[1].displayName == "Beta")
        #expect(updated[1].symbolName == "star.fill")
        #expect(updated[1].tint == .orange)

        // Move up/down and clamp at edges.
        #expect(CustomFolderStore.moving(id: a.id, direction: -1, in: list).map(\.id) == [a.id, b.id, c.id])
        #expect(CustomFolderStore.moving(id: c.id, direction: 1, in: list).map(\.id) == [a.id, b.id, c.id])
        #expect(CustomFolderStore.moving(id: b.id, direction: -1, in: list).map(\.id) == [b.id, a.id, c.id])
        #expect(CustomFolderStore.moving(id: b.id, direction: 1, in: list).map(\.id) == [a.id, c.id, b.id])

        // Remove.
        #expect(CustomFolderStore.removing(id: b.id, from: list).map(\.id) == [a.id, c.id])
    }

    @Test func innerItemCustomIDNameAndTarget() {
        let f = folder("Work", path: "/Users/test/Work", symbol: "briefcase.fill", tint: .teal)
        let item = InnerItem.custom(f)
        #expect(item.id == "inner.custom.\(f.id.uuidString)")
        #expect(item.displayName == "Work")
        #expect(item.target() == .folder(URL(fileURLWithPath: "/Users/test/Work", isDirectory: true)))
        #expect(item.extraStackFolders().isEmpty)
        #expect(StackSort.policy(for: item) == .name)
    }

    @Test func ringModelOrdersCustomFoldersBetweenBuiltInsAndSettings() {
        let f1 = folder("One")
        let f2 = folder("Two")
        let app = AppItem(id: "app.a", name: "A", url: nil, isRunning: false)
        let items: [InnerItem] = [.settings, .custom(f1), .documents, .custom(f2), .custom(f1), .applications]

        let ringOn = RingModel(
            pinned: [app], recent: [], running: [], options: .init(showInnerRing: true, innerItems: items))
        #expect(
            ringOn.innerEntries == [
                .item(id: "inner.applications"),
                .item(id: "inner.documents"),
                .item(id: "inner.custom.\(f1.id.uuidString)"),
                .item(id: "inner.custom.\(f2.id.uuidString)"),
                .item(id: "inner.settings"),
            ])
        #expect(ringOn.item(id: "inner.custom.\(f1.id.uuidString)") == .inner(.custom(f1)))

        let ringOff = RingModel(
            pinned: [app], recent: [], running: [], options: .init(showInnerRing: false, innerItems: items))
        #expect(ringOff.innerEntries.isEmpty)
        #expect(
            ringOff.outerEntries == [
                .item(id: "app.a"),
                .divider(span: 1),
                .item(id: "inner.applications"),
                .item(id: "inner.documents"),
                .item(id: "inner.custom.\(f1.id.uuidString)"),
                .item(id: "inner.custom.\(f2.id.uuidString)"),
                .item(id: "inner.settings"),
                .item(id: "bin"),
            ])
        #expect(ringOff.item(id: "inner.custom.\(f2.id.uuidString)") == .inner(.custom(f2)))
    }

    @Test func ringOptionsLoadIncludesCustomFoldersBeforeSettings() {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }

        let f1 = folder("Code", symbol: "terminal.fill", tint: .green)
        let f2 = folder("Photos", symbol: "photo.fill", tint: .pink)
        CustomFolderStore.save([f1, f2], to: defaults)
        defaults.set(false, forKey: SettingsKey.showDownloads)

        let loaded = RingModel.Options.load(from: defaults)
        #expect(loaded.innerItems == [.applications, .documents, .custom(f1), .custom(f2), .settings])
    }

    @Test func settingsStoreExportsImportsAndKeepsCustomFoldersOnReset() throws {
        let (defaultsA, nameA) = makeDefaults()
        let (defaultsB, nameB) = makeDefaults()
        defer {
            defaultsA.removePersistentDomain(forName: nameA)
            defaultsB.removePersistentDomain(forName: nameB)
        }

        let storeA = SettingsStore(defaults: defaultsA)
        let storeB = SettingsStore(defaults: defaultsB)
        storeA.registerDefaults()
        storeB.registerDefaults()

        let pinned = [folder("Projects", symbol: "hammer.fill", tint: .indigo)]
        CustomFolderStore.save(pinned, to: defaultsA)

        let exported = try storeA.exportJSON()
        let report = try storeB.importJSON(exported)
        #expect(report.skipped.isEmpty && report.ignored.isEmpty)
        #expect(CustomFolderStore.load(from: defaultsB) == pinned)

        storeA.reset()
        #expect(CustomFolderStore.load(from: defaultsA) == pinned)
    }
}
