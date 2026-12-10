import Foundation

/// Settings › About › Send feedback: a `mailto:` draft (user decision 2026-12-10: email, to the developer).
public enum FeedbackMail {
    public static let address = "feedback@odocku.invalid"

    /// Subject names the app version; the body starts with the versions so reports are actionable.
    public static func url(version: AppVersion, macOS: String) -> URL? {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address
        parts.queryItems = [
            URLQueryItem(name: "subject", value: "Odocku feedback (\(version.version))"),
            URLQueryItem(name: "body", value: "\n\n—\nOdocku \(version.version) (\(version.build)) · macOS \(macOS)\n"),
        ]
        return parts.url
    }
}
