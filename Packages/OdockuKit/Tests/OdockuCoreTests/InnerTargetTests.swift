import Foundation
import Testing

@testable import OdockuCore

@Suite("InnerTarget")
struct InnerTargetTests {
    private let home = URL(fileURLWithPath: "/Users/test", isDirectory: true)

    @Test func foldersHangOffHome() {
        #expect(InnerItem.downloads.target(home: home) == .folder(URL(fileURLWithPath: "/Users/test/Downloads/")))
        #expect(InnerItem.documents.target(home: home) == .folder(URL(fileURLWithPath: "/Users/test/Documents/")))
    }

    @Test func applicationsIsTheSystemFolder() {
        #expect(InnerItem.applications.target(home: home) == .folder(URL(fileURLWithPath: "/Applications/")))
    }

    @Test func settingsOpensOdockuSettings() {
        #expect(InnerItem.settings.target(home: home) == .settings)
    }

}

@Suite("InnerItem extra stack folders")
struct InnerItemExtraFoldersTests {
    @Test func applicationsAlsoListsTheUserApplicationsFolder() {
        let home = URL(fileURLWithPath: "/Users/test/")
        #expect(InnerItem.applications.extraStackFolders(home: home) == [URL(fileURLWithPath: "/Users/test/Applications/")])
        #expect(InnerItem.downloads.extraStackFolders(home: home).isEmpty)
    }
}
