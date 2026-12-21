import SwiftUI

/// Design tokens from the "Glass" variable collection in odocku UI.fig. See docs/design/DESIGN.md.
public enum GlassTokens {
    /// True on macOS 26+ where native Liquid Glass APIs are available.
    public static var supportsLiquidGlass: Bool {
        if #available(macOS 26.0, *) { true } else { false }
    }

    public enum Color {
        public static let labelPrimary = SwiftUI.Color(red: 0x1D / 255, green: 0x1D / 255, blue: 0x1F / 255)
        public static let labelSecondary = SwiftUI.Color(red: 0x6E / 255, green: 0x6E / 255, blue: 0x73 / 255)
        public static let separator = SwiftUI.Color.primary.opacity(0.24)
        public static let danger = SwiftUI.Color(red: 1, green: 0x3B / 255, blue: 0x30 / 255)
        public static let success = SwiftUI.Color(red: 0x30 / 255, green: 0xD1 / 255, blue: 0x58 / 255)
        /// Desktop dim behind the open ring (General › Dim the desktop); was 0.18 with the old full-screen scrim.
        public static let dim = NSColor.black.withAlphaComponent(0.28)
        /// Ring surfaces when Liquid Glass is off (General › Liquid Glass ring): near-opaque, adapts to light/dark.
        public static let solidSurface = SwiftUI.Color(nsColor: .windowBackgroundColor).opacity(0.94)
        public static let solidSurfaceStroke = SwiftUI.Color.primary.opacity(0.12)
        /// Subtle rim stroke for macOS 14–15 frosted material fallbacks.
        public static let materialStroke = SwiftUI.Color.primary.opacity(0.18)
    }

    /// Ring open/close motion: a small swirl that grows out of the pointer. Reduce Motion keeps only the fade.
    public enum Motion {
        /// The ring grows from this scale, anchored at the pointer. The glass platter is never faded or
        /// transformed (it pops when the animation settles); it animates its real size instead.
        public static let openScale: CGFloat = 0.05
        /// …with a slight clockwise turn (degrees) into place.
        public static let openSpin: Double = -12
        public static let openDuration: Double = 0.24
        public static let openBounce: Double = 0
        public static let closeDuration: Double = 0.14
        /// Reduce Motion: whole-window fade.
        public static let fadeDuration: Double = 0.15
    }

    /// Ring styling constants. Sizes come from `OdockuCore.RingGeometry` (content-fitted).
    public enum Ring {
        /// Room the ring panel keeps around its contents for glass shadows; around the platter it adds a
        /// popped icon's size on top (see `RingCanvas`).
        public static let canvasPadding: CGFloat = 32
        public static let runningDot: CGFloat = 4
        public static let runningDotGap: CGFloat = 3
        public static let recentOpacity: Double = 0.62
        public static let hoverScale: CGFloat = 1.3
        /// Outer-track icons magnify like the Dock and pop out past the platter rim.
        public static let popScale: CGFloat = 1.6
        /// Extra outward lift (points) on top of keeping the icon's inner edge on the track.
        public static let popLift: CGFloat = 6
        /// Hover pop and the neighbours' slide along the arc share one spring.
        public static let hoverSpring = Animation.spring(duration: 0.25, bounce: 0.2)
        /// Dock separators are narrow: a divider takes half a slot.
        public static let dividerSpan: Double = 0.5
        public static let dividerWidth: CGFloat = 1.5

        /// Hub buttons and inner items are plain fills on the bands (never glass-on-glass).
        public static let chipFill: Double = 0.12
        public static let chipStroke: Double = 0.20
        public static let tintedChipFill: Double = 0.28
        public static let tintedChipFillLight: Double = 0.82
        public static let tintedChipStroke: Double = 0.55
        public static let tintedGlyphShadowOpacity: Double = 0.35
        public static let tintedGlyphShadowRadius: CGFloat = 1.5
        public static let innerGlyphRatio: CGFloat = 0.42

        public static let hubSpacing: CGFloat = 2

        /// Drag-to-reorder: movement before a press becomes a drag (taps still open apps).
        public static let dragMinDistance: CGFloat = 4
        /// Dragged icon's opacity once the pointer leaves the platter (it will be removed on release).
        public static let dragOutsideOpacity: Double = 0.35
        /// The dragged app's origin slot: invisible but still hit-testable, so its gesture keeps running.
        public static let dragOriginOpacity: Double = 0.001
        public static let dragFade = Animation.easeOut(duration: 0.12)
        /// Accent border on a folder slot targeted by an incoming file drag.
        public static let dropStrokeWidth: CGFloat = 2

        // MARK: Ring full (second ring / pages)
        /// Screen room kept free around a full ring: its max platter radius is half the usable height minus this.
        public static let fullScreenMargin: CGFloat = 40
        /// Scroll distance (points) of one trackpad gesture that turns a page.
        public static let pageScrollThreshold: Double = 36
        /// Slot content crossfades on a page change (the glass never animates).
        public static let pageFade = Animation.easeInOut(duration: 0.18)
        /// Page dots below the platter: not glass.
        public static let pageDot: CGFloat = 6
        public static let pageDotGap: CGFloat = 8
        public static let pageDotSpacing: CGFloat = 6
        public static let pageDotActiveOpacity: Double = 0.95
        public static let pageDotOpacity: Double = 0.35
        /// Extra room the screen clamp keeps below a paged ring for its dots.
        public static let pageDotsReserve: CGFloat = pageDotGap + pageDot + 6
    }

    /// Hub stats (CPU, GPU, RAM percentages and live network throughput).
    public enum Gauge {
        /// Seconds between samples while the ring is open.
        public static let sampleInterval: Double = 1
        /// Delay before the second CPU/network sample, so the first readings show quickly.
        public static let firstCPUSampleDelay: Double = 0.3
        /// Box the complication block must fit, as fractions of the hub diameter (stays inside the circle).
        public static let textWidthRatio: CGFloat = 0.84
        public static let textHeightRatio: CGFloat = 0.72
        /// Primary metric number size as a fraction of the hub diameter, clamped to a range.
        public static let textFontRatio: CGFloat = 0.135
        public static let textFontMin: CGFloat = 11
        public static let textFontMax: CGFloat = 18
        /// Slightly larger sizing when CPU/GPU/RAM appear alone without network speed below.
        public static let textSoloFontRatio: CGFloat = 0.155
        public static let textSoloFontMax: CGFloat = 20
        /// Smallest size tried when even `textFontMin` doesn't fit a tiny hub (text is never truncated).
        public static let textFontFloor: CGFloat = 8
        /// Top zone: 3-column CPU · GPU · RAM equator styling.
        public static let metricLabelRatio: CGFloat = 0.60
        public static let metricLabelMin: CGFloat = 6.5
        public static let metricLabelTracking: CGFloat = 0.4
        public static let metricStackSpacing: CGFloat = 1
        public static let metricColumnSpacing: CGFloat = 8
        /// Bottom zone: compact `↓`/`↑` network speed rows.
        public static let networkFontScale: CGFloat = 0.84
        public static let networkUnitScale: CGFloat = 0.80
        public static let networkArrowScale: CGFloat = 0.76
        public static let networkRowSpacing: CGFloat = 2
        public static let networkColumnGap: CGFloat = 4
        public static let networkUnitGap: CGFloat = 2
        /// Hairline capsule divider and vertical spacing between top and bottom zones.
        public static let sectionSpacing: CGFloat = 6
        public static let dividerWidthRatio: CGFloat = 0.36
        public static let dividerOpacity: Double = 0.18
        public static let dividerHeight: CGFloat = 0.75
        /// Muted micro-labels and units on the clear glass disc.
        public static let textLabelOpacity: Double = 0.56
        public static let unitOpacity: Double = 0.68
        /// Subtle tinted arrows for download (`↓`) and upload (`↑`).
        public static let downloadArrowColor = SwiftUI.Color(red: 0.45, green: 0.84, blue: 1.0)
        public static let uploadArrowColor = SwiftUI.Color(red: 0.54, green: 0.92, blue: 0.72)
        public static let downloadArrowLightColor = SwiftUI.Color(red: 0.0, green: 0.48, blue: 0.85)
        public static let uploadArrowLightColor = SwiftUI.Color(red: 0.12, green: 0.62, blue: 0.34)
        /// Subtle drop shadow keeping white text legible over bright wallpaper without a muddy halo.
        public static let textShadowOpacity: Double = 0.34
        public static let textShadowRadius: CGFloat = 1.5
        public static let textShadowY: CGFloat = 0.5
        /// Level changes ease over this long.
        public static let levelDuration: Double = 0.8
        /// Fade when a slot is hovered / un-hovered.
        public static let fadeDuration: Double = 0.18
    }

    /// Dock-style notification badge on a ring icon's top-trailing corner.
    public enum Badge {
        public static let height: CGFloat = 16
        public static let fontSize: CGFloat = 11
        public static let horizontalPadding: CGFloat = 4
        /// Shift outward from the icon's corner (x right, y up).
        public static let offsetX: CGFloat = 5
        public static let offsetY: CGFloat = 5
        public static let color = SwiftUI.Color.red
        public static let textColor = SwiftUI.Color.white
    }

    /// Hint pill at the bottom of the screen (`01-ring-invoked.png`).
    public enum Hint {
        public static let bottomMargin: CGFloat = 46
        public static let height: CGFloat = 40
        public static let horizontalPadding: CGFloat = 18
        public static let groupSpacing: CGFloat = 16
        public static let keyToLabel: CGFloat = 6
        public static let keyPaddingH: CGFloat = 6
        public static let keyPaddingV: CGFloat = 2
        public static let keyCorner: CGFloat = 5
        /// Gap the ring must leave above the pill; closer than this and the pill is not shown.
        public static let ringClearance: CGFloat = 8
        /// Width of the hint's own panel, centred at the bottom of the screen (wider than the pill).
        public static let panelWidth: CGFloat = 640
    }

    /// App and custom-folder rows in Settings lists (Activation › Disabled in these apps, Ring › Custom folders).
    public enum SettingsList {
        public static let iconSize: CGFloat = 16
        public static let folderChipSize: CGFloat = 24
        public static let popoverWidth: CGFloat = 304
        public static let popoverPadding: CGFloat = 14
        public static let popoverSpacing: CGFloat = 12
        public static let symbolColumns: Int = 6
        public static let symbolCellSize: CGFloat = 34
        public static let symbolGlyphSize: CGFloat = 15
        public static let symbolCornerRadius: CGFloat = 8
        public static let tintSwatchSize: CGFloat = 18
        public static let tintSwatchSpacing: CGFloat = 3
        public static let tintNoneGlyphRatio: CGFloat = 0.55
        public static let tintRingWidth: CGFloat = 2
        public static let tintSelectedInset: CGFloat = 2
        public static let selectedCellFillOpacity: Double = 0.18
        public static let selectedCellStrokeOpacity: Double = 0.65
        public static let neutralSwatchOpacity: Double = 0.16
        public static let neutralSwatchStrokeOpacity: Double = 0.30
    }

    /// Shortcut recorder pill (`glass-ui-kit.png`, `wire-05` "Shortcut recorder — states").
    public enum Recorder {
        public static let minWidth: CGFloat = 132
        public static let height: CGFloat = 28
        public static let horizontalPadding: CGFloat = 10
        public static let clearButtonSpacing: CGFloat = 6
        public static let captionSpacing: CGFloat = 4
        public static let borderWidth: CGFloat = 1.5
        public static let restFill = SwiftUI.Color.primary.opacity(0.08)
    }

    /// Window previews beside the ring: bare thumbnails, no platter or text (user decision 2026-12-09).
    public enum Preview {
        public static let thumbnailWidth: CGFloat = 200
        public static let thumbnailHeight: CGFloat = 125
        public static let thumbnailCorner: CGFloat = 10
        public static let tileSpacing: CGFloat = 12
        /// Lifts the thumbnails off the desktop (they are screenshots, not glass).
        public static let shadowOpacity: Double = 0.3
        public static let shadowRadius: CGFloat = 10
        public static let shadowY: CGFloat = 4
        /// App icon shown instead of a thumbnail (minimised window, no Screen Recording).
        public static let iconSize: CGFloat = 64
        public static let fadedOpacity: Double = 0.45
        /// Close (x) button on the hovered thumbnail's top-leading corner.
        public static let closeButtonSize: CGFloat = 22
        public static let closeButtonInset: CGFloat = 6
        public static let closeGlyphSize: CGFloat = 10
        public static let hoverStrokeWidth: CGFloat = 2
        /// One dot per window under the thumbnails; the hovered window's dot is lit.
        public static let dotSize: CGFloat = 5
        public static let dotSpacing: CGFloat = 5
        public static let dotsTopSpacing: CGFloat = 10
        public static let dotDimOpacity: Double = 0.4
        /// Clear space between the ring (or popped icon) and the nearest thumbnail.
        public static let gapFromRing: CGFloat = 18
        public static let screenMargin: CGFloat = 12
        /// Previews show the moment an app is hovered (user decision 2026-12-09); the setting can add a delay.
        public static let defaultHoverDelay: Double = 0
        /// Longest wait for thumbnails before the previews show anyway (app icons stand in until they land).
        /// Prefetched ones are ready in well under a frame.
        public static let revealTimeout: Double = 0.08
        /// Time the pointer may spend between slot and thumbnails before they close.
        public static let gracePeriod: Double = 0.3
        /// Thumbnails grow out of the edge facing the ring.
        public static let openScale: CGFloat = 0.6
        public static let openDuration: Double = 0.18
    }

    /// Stacks (Downloads, Documents, Applications) beside the ring (user decision 2026-12-09).
    public enum Stack {
        /// Menu aim: the pointer must pause this long (seconds) on an app before it takes the hover from a stack it was heading to.
        public static let aimGrace: Double = 0.3
        public static let gapFromRing: CGFloat = 18
        public static let screenMargin: CGFloat = 12
        /// List: the stock menu's assumed size, used only to pick its side and position beside the ring.
        public static let listEstimate = CGSize(width: 240, height: 300)
        public static let iconSize: CGFloat = 48
        /// Fan: at most this many items including the Open in Finder chip; each takes `fanStep` of height.
        public static let maxFanItems = 10
        public static let fanStep: CGFloat = 54
        /// Trackpad scroll distance (points) per fan entry.
        public static let fanScrollUnit: Double = 14
        /// Horizontal bow per index squared (points): the column curves away from the ring.
        public static let fanBow: CGFloat = 1.1
        public static let labelGap: CGFloat = 8
        public static let labelMaxWidth: CGFloat = 180
        public static let labelHPadding: CGFloat = 10
        public static let labelVPadding: CGFloat = 4
        public static let hoverScale: CGFloat = 1.12
        /// Items grow out of the anchor; the grid slides in this far from the ring.
        public static let slideDistance: CGFloat = 14
        public static let spring = Animation.spring(duration: 0.28, bounce: 0.12)
        /// Delay between consecutive fan items as they open.
        public static let staggerDelay: Double = 0.012

        public static let gridMaxColumns = 4
        public static let gridMaxVisibleRows = 4
        public static let gridCellWidth: CGFloat = 92
        public static let gridCellHeight: CGFloat = 88
        public static let gridPadding: CGFloat = 12
        public static let gridCorner: CGFloat = 26
        public static let gridHeaderHeight: CGFloat = 26
        public static let gridHeaderSpacing: CGFloat = 4
        public static let gridMinWidth: CGFloat = 304
        public static let gridMinHeight: CGFloat = 240
        public static let gridDefaultWidth: CGFloat = 392
        public static let gridDefaultHeight: CGFloat = 402
        public static let resizeHandleSize: CGFloat = 20
        public static let resizeGlyphSize: CGFloat = 9
        public static let resizeHandleOutset: CGFloat = 4
        public static let gridEmptyHeight: CGFloat = 112
        public static let emptyIconSize: CGFloat = 28
        public static let emptySpacing: CGFloat = 6
        public static let breadcrumbIconSize: CGFloat = 9
        public static let breadcrumbCorner: CGFloat = 6
        public static let breadcrumbPaddingH: CGFloat = 5
        public static let breadcrumbPaddingV: CGFloat = 2
        public static let headerButtonSize: CGFloat = 24
        public static let headerButtonGroupSpacing: CGFloat = 2
        public static let menuIconSize: CGFloat = 16
        /// If `probeAccess` hasn't returned in this many seconds, macOS is blocking on the TCC Files & Folders prompt.
        public static let tccPromptDismissDelay: Double = 0.2
        public static let permissionCardWidth: CGFloat = 300
        public static let permissionCardHeight: CGFloat = 212
        public static let permissionCardPadding: CGFloat = 18
        public static let permissionCardSpacing: CGFloat = 10
        public static let permissionIconSize: CGFloat = 28
        public static let thumbnailCorner: CGFloat = 6
        public static let thumbnailShadowOpacity: Double = 0.25
        public static let thumbnailShadowRadius: CGFloat = 3
        public static let thumbnailShadowY: CGFloat = 1

        public static let quickLookSize = CGSize(width: 420, height: 420)
        public static let quickLookGap: CGFloat = 12
        public static let quickLookPadding: CGFloat = 12
        public static let quickLookHeaderHeight: CGFloat = 28
        public static let quickLookHeaderSpacing: CGFloat = 8
        public static let quickLookZoomButtonGap: CGFloat = 2
        public static let quickLookContentCorner: CGFloat = 14
        public static let selectionStrokeWidth: CGFloat = 2
        public static let selectionCorner: CGFloat = 10
        public static let selectionFillOpacity: Double = 0.14
        public static let dropStrokeWidth: CGFloat = 2
        public static let multiStackGap: CGFloat = 12
        public static let openIndicatorStrokeWidth: CGFloat = 1.75
    }

    /// Menu bar extra (stock menu; only the header icon is sized here).
    public enum MenuBar {
        public static let headerIconSize: CGFloat = 28
    }

    /// Settings window metrics (stock controls otherwise).
    public enum Settings {
        /// App icon in the About pane header.
        public static let aboutIconSize: CGFloat = 64
        /// First-open size of the Settings window (it remembers the user's size after that).
        public static let windowSize = CGSize(width: 760, height: 540)
    }

    /// First-run welcome guide (design: 06-07-menubar-onboarding.png, left window).
    public enum Onboarding {
        public static let windowSize = CGSize(width: 560, height: 530)
        public static let cornerRadius: CGFloat = 28
        public static let padding: CGFloat = 32
        public static let iconSize: CGFloat = 112
        public static let rowIconSize: CGFloat = 36
        public static let rowCornerRadius: CGFloat = 14
        public static let rowPadding: CGFloat = 12
        public static let rowSpacing: CGFloat = 12
        public static let rowFill: Double = 0.55
        public static let pendingRowStroke: Double = 0.9
        public static let dot: CGFloat = 6
        public static let activeDotWidth: CGFloat = 18
        public static let dotSpacing: CGFloat = 6
        public static let inactiveDotOpacity: Double = 0.25
        public static let contentWidth: CGFloat = 440
        public static let pageSwitch = Animation.easeInOut(duration: 0.2)
    }
}
