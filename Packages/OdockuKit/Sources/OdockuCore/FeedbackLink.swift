import Foundation

/// Settings › About › Feedback: a prefilled GitHub new-issue page (user decision 2026-12-11; replaces the Mail draft).
public enum FeedbackLink {
    public static let repository = "https://github.com/pers0n4ljesus/odocku"

    /// Title names the app version; the body starts with the versions so reports are actionable.
    public static func url(version: AppVersion, macOS: String) -> URL? {
        var parts = URLComponents(string: repository + "/issues/new")
        parts?.queryItems = [
            URLQueryItem(name: "title", value: "Feedback (\(version.version))"),
            URLQueryItem(name: "body", value: "\n\n—\nOdocku \(version.version) (\(version.build)) · macOS \(macOS)\n"),
        ]
        return parts?.url
    }
}
