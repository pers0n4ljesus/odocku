import AppKit

/// General › Appearance › Theme.
public enum Theme: String, CaseIterable, Codable, Sendable {
    case system, light, dark

    @MainActor
    public func apply() {
        NSApp.appearance =
            switch self {
            case .system: nil
            case .light: NSAppearance(named: .aqua)
            case .dark: NSAppearance(named: .darkAqua)
            }
    }
}
