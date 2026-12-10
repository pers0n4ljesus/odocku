import Foundation
import Testing
@testable import OdockuCore

@Suite struct DockBadgeTests {
    @Test func normalizeCases() {
        #expect(DockBadge.normalize("3") == "3")
        #expect(DockBadge.normalize(" 12 ") == "12")
        #expect(DockBadge.normalize("") == nil)
        #expect(DockBadge.normalize("  ") == nil)
        #expect(DockBadge.normalize(nil) == nil)
        #expect(DockBadge.normalize("•") == "•")
    }

    @Test func matchHandlesSlashesAndNilURL() {
        let apps = [
            AppItem(id: "mail", name: "Mail", url: URL(fileURLWithPath: "/System/Applications/Mail.app"), isRunning: true),
            AppItem(id: "none", name: "None", url: nil, isRunning: false),
            AppItem(id: "calc", name: "Calc", url: URL(fileURLWithPath: "/System/Applications/Calculator.app"), isRunning: false),
        ]
        let labels: [URL: String] = [
            URL(string: "file:///System/Applications/Mail.app/")!: " 5 ",
            URL(string: "file:///System/Applications/./Mail.app")!: "5",
        ]
        let result = DockBadge.match(labels: labels, apps: apps)
        #expect(result == ["mail": "5"])
    }

    @Test func accessibility() {
        #expect(DockBadge.accessibilityValue("3") == "3 notifications")
        #expect(DockBadge.accessibilityValue("1") == "1 notification")
        #expect(DockBadge.accessibilityValue("•") == "notification")
    }
}
