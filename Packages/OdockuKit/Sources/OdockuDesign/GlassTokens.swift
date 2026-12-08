import SwiftUI

/// Design tokens from the "Glass" variable collection in odocku UI.fig. See docs/design/DESIGN.md.
public enum GlassTokens {
    public enum Color {
        public static let labelPrimary = SwiftUI.Color(red: 0x1D / 255, green: 0x1D / 255, blue: 0x1F / 255)
        public static let labelSecondary = SwiftUI.Color(red: 0x6E / 255, green: 0x6E / 255, blue: 0x73 / 255)
        public static let separator = SwiftUI.Color.white.opacity(0.40)
        public static let well = SwiftUI.Color(red: 0x0B / 255, green: 0x08 / 255, blue: 0x20 / 255).opacity(0.16)
        public static let danger = SwiftUI.Color(red: 1, green: 0x3B / 255, blue: 0x30 / 255)
        public static let success = SwiftUI.Color(red: 0x30 / 255, green: 0xD1 / 255, blue: 0x58 / 255)
    }

    /// Ring styling constants. Sizes come from `OdockuCore.RingGeometry` (content-fitted).
    public enum Ring {
        public static let runningDot: CGFloat = 4
        public static let runningDotGap: CGFloat = 3
        public static let recentOpacity: Double = 0.62
        public static let hoverScale: CGFloat = 1.3
        /// Outer-track icons magnify like the Dock and pop out past the platter rim.
        public static let popScale: CGFloat = 1.6
        /// Extra outward lift (points) on top of keeping the icon's inner edge on the track.
        public static let popLift: CGFloat = 6
        public static let innerStartAngle: Double = 315
        /// Dock separators are narrow: a divider takes half a slot.
        public static let dividerSpan: Double = 0.5
        public static let dividerWidth: CGFloat = 1.5

        public static let wellStroke: Double = 0.12
        /// Hub and inner items are plain fills (never glass-on-glass).
        public static let chipFill: Double = 0.12
        public static let chipStroke: Double = 0.20
        public static let innerGlyphRatio: CGFloat = 0.42

        public static let hubSpacing: CGFloat = 2
        public static let hubSearchGlyphSize: CGFloat = 15
        public static let hubButtonSize: CGFloat = 20
        public static let hubButtonGlyphSize: CGFloat = 10
        public static let hubButtonSpacing: CGFloat = 6
    }
}
