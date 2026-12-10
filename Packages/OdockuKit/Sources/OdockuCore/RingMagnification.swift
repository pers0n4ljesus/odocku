import Foundation

/// Hover magnification of outer-ring icons (Settings › Ring › Magnification).
public struct RingMagnification: Sendable, Equatable {
    public static let range: ClosedRange<Double> = 1.2...2.0
    public static let defaultAmount: Double = 1.6

    public var isEnabled: Bool
    public var amount: Double

    public init(isEnabled: Bool = true, amount: Double = defaultAmount) {
        self.isEnabled = isEnabled
        self.amount = amount.isFinite ? min(max(amount, Self.range.lowerBound), Self.range.upperBound) : Self.defaultAmount
    }

    /// Scale of the hovered icon; 1 when magnification is off.
    public var scale: Double { isEnabled ? amount : 1 }

    public static func load(from defaults: UserDefaults = .standard) -> RingMagnification {
        RingMagnification(
            isEnabled: defaults.object(forKey: SettingsKey.magnification) as? Bool ?? true,
            amount: defaults.object(forKey: SettingsKey.magnificationAmount) as? Double ?? defaultAmount)
    }
}
