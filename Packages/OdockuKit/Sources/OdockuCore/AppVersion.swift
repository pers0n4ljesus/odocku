/// The app's marketing version and build number, as shown in Settings › About and feedback mail.
public struct AppVersion: Equatable, Sendable {
    public let version: String
    public let build: String

    public init(version: String, build: String) {
        self.version = version
        self.build = build
    }

    /// Reads `CFBundleShortVersionString` / `CFBundleVersion`; missing values become "?" (e.g. in tests).
    public init(infoDictionary: [String: Any]?) {
        self.init(
            version: infoDictionary?["CFBundleShortVersionString"] as? String ?? "?",
            build: infoDictionary?["CFBundleVersion"] as? String ?? "?")
    }

    /// "Version 0.1.0 (1)", like the stock About panel.
    public var display: String { "Version \(version) (\(build))" }
}
