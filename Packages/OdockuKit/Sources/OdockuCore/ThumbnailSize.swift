import Foundation

/// Preview thumbnail size setting: the width in points; the height keeps the 16:10 aspect.
public enum ThumbnailSize {
    public static let range: ClosedRange<Double> = 140...320
    public static let defaultWidth: Double = 200
    /// Height over width.
    public static let aspect: Double = 125.0 / 200.0

    public static func height(forWidth width: Double) -> Double { (width * aspect).rounded() }

    /// Reads `SettingsKey.thumbnailSize`, clamped to `range`; missing → default.
    public static func loadWidth(defaults: UserDefaults = .standard) -> Double {
        let value = defaults.object(forKey: SettingsKey.thumbnailSize) as? Double ?? defaultWidth
        return min(max(value, range.lowerBound), range.upperBound)
    }
}
