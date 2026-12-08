import SwiftUI

/// Design tokens from the "Glass" variable collection in odocku UI.fig. See docs/design/DESIGN.md.
public enum GlassTokens {
    public enum Color {
        public static let labelPrimary = SwiftUI.Color(red: 0x1D / 255, green: 0x1D / 255, blue: 0x1F / 255)
        public static let labelSecondary = SwiftUI.Color(red: 0x6E / 255, green: 0x6E / 255, blue: 0x73 / 255)
        public static let tintRegular = SwiftUI.Color.white.opacity(0.18)
        public static let tintStrong = SwiftUI.Color.white.opacity(0.72)
        public static let separator = SwiftUI.Color.white.opacity(0.40)
        public static let well = SwiftUI.Color(red: 0x0B / 255, green: 0x08 / 255, blue: 0x20 / 255).opacity(0.16)
        public static let danger = SwiftUI.Color(red: 1, green: 0x3B / 255, blue: 0x30 / 255)
        public static let success = SwiftUI.Color(red: 0x30 / 255, green: 0xD1 / 255, blue: 0x58 / 255)
    }

    /// Ring metrics at the default "Ring size" (points).
    public enum Ring {
        public static let diameter: CGFloat = 576
        public static let slotTrackRadius: CGFloat = 240
        public static let wellDiameter: CGFloat = 384
        public static let innerItemRadius: CGFloat = 122
        public static let innerItemDiameter: CGFloat = 48
        public static let hubDiameter: CGFloat = 148
        public static let slotSize: CGFloat = 58
        public static let slotCornerRadius: CGFloat = 15
        public static let runningDot: CGFloat = 4
        public static let recentOpacity: Double = 0.62
        public static let hoverScale: CGFloat = 1.3
    }
}
