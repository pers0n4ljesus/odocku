import Foundation
import Testing

@testable import OdockuCore

@Suite("InnerTarget")
struct InnerTargetTests {
    private let home = URL(fileURLWithPath: "/Users/test", isDirectory: true)

    @Test func launchpadOpensTheAppsLauncher() {
        #expect(InnerItem.launchpad.target(home: home) == .app(URL(fileURLWithPath: "/System/Applications/Apps.app")))
    }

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

    @Test func minimisedWindowsWaitsForTheWindowService() {
        #expect(InnerItem.minimisedWindows.target(home: home) == .unavailable)
    }
}
