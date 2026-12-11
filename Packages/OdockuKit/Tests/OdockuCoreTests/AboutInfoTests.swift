import Foundation
import Testing
@testable import OdockuCore

struct AboutInfoTests {
    @Test func versionReadsBundleKeys() {
        let v = AppVersion(infoDictionary: ["CFBundleShortVersionString": "0.1.0", "CFBundleVersion": "12"])
        #expect(v == AppVersion(version: "0.1.0", build: "12"))
        #expect(v.display == "Version 0.1.0 (12)")
    }

    @Test func versionFallsBackWhenKeysMissing() {
        #expect(AppVersion(infoDictionary: nil).display == "Version ? (?)")
    }

    @Test func feedbackLinkIsEncodedIssueUrlWithVersions() throws {
        let url = try #require(FeedbackLink.url(version: AppVersion(version: "0.1.0", build: "7"), macOS: "26.2"))
        #expect(url.scheme == "https")
        let parts = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(parts.host == "github.com")
        #expect(parts.path == "/pers0n4ljesus/odocku/issues/new")
        let items = Dictionary(uniqueKeysWithValues: (parts.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        #expect(items["title"] == "Feedback (0.1.0)")
        #expect(items["body"]?.contains("Odocku 0.1.0 (7) · macOS 26.2") == true)
        #expect(!url.absoluteString.contains(" "))
    }
}
