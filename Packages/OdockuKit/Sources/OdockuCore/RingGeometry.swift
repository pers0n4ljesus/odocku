import Foundation

/// Content-fitted ring geometry (user decision 2026-12-08). The track is as small as the items allow,
/// like the Dock's length. All ratios are named constants here: this type is the geometry spec.
///
/// The glass is a ring, never a disc (user decision 2026-12-08): an outer band carrying the track and the
/// hub disc. Inner items sit on clear space between them, in a zone sized as if it were a band.
/// Lengths are points; small constants are authored for a 48pt slot and scale with `slotSize`.
public struct RingGeometry: Sendable, Equatable {
    // MARK: Spec (authored at `referenceSlot`)
    public static let referenceSlot: Double = 48
    public static let minSlot: Double = 36
    public static let maxSlot: Double = 72
    /// The Dock's default `tilesize` when the preference is missing.
    public static let defaultSlot: Double = 48
    public static let itemGap: Double = 6
    public static let hubDiameterInSlots: Double = 2.45
    public static let innerDiameterInSlots: Double = 0.6
    /// See-through gap between neighbouring glass bands (and between the hub and the band around it).
    public static let bandGap: Double = 6
    /// Inner items' inset from the inner band's edges.
    public static let innerBandPadding: Double = 5
    /// Room between the track's item edges and the outer band's edges (fits the running dot).
    public static let platterMargin: Double = 10
    public static let dividerReachInSlots: Double = 0.4  // half of 0.8 slot, each side of the track

    public let units: Double
    public let slotSize: Double
    public let hasInnerRing: Bool
    /// Set when a second, concentric ring surrounds the first: the second track's radius. The first track
    /// then sits one band stride inside it instead of fitting its content.
    public let outerTrackRadius: Double?
    /// Number of inner-ring items (0 when unknown/empty); widens the inner ring if needed to avoid crowding.
    public let innerCount: Int

    public init(
        units: Double, slotSize: Double, hasInnerRing: Bool, outerTrackRadius: Double? = nil, innerCount: Int = 0
    ) {
        self.units = max(0, units)
        self.slotSize = Self.clampedSlot(slotSize)
        self.hasInnerRing = hasInnerRing
        self.outerTrackRadius = outerTrackRadius.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }
        self.innerCount = max(0, innerCount)
    }

    public static func clampedSlot(_ value: Double) -> Double {
        guard value.isFinite else { return defaultSlot }
        return min(max(value, minSlot), maxSlot)
    }

    private var scale: Double { slotSize / Self.referenceSlot }

    public var pitch: Double { slotSize + Self.itemGap * scale }
    public var hubDiameter: Double { slotSize * Self.hubDiameterInSlots }
    public var hubRadius: Double { hubDiameter / 2 }
    public var innerItemDiameter: Double { (slotSize * Self.innerDiameterInSlots).rounded() }
    public var innerBandInnerRadius: Double { hubRadius + Self.bandGap * scale }
    public var innerItemRadius: Double {
        let base = innerBandInnerRadius + Self.innerBandPadding * scale + innerItemDiameter / 2
        guard innerCount > 0 else { return base }
        let innerPitch = innerItemDiameter + Self.itemGap * scale
        let fitted = Double(innerCount) * innerPitch / (2 * .pi)
        return max(base, fitted)
    }
    public var innerBandOuterRadius: Double {
        innerItemRadius + innerItemDiameter / 2 + Self.innerBandPadding * scale
    }
    public var minTrackRadius: Double {
        (hasInnerRing ? innerBandOuterRadius : hubRadius) + Self.bandGap * scale + Self.platterMargin * scale
            + slotSize / 2
    }
    /// Track-to-track distance of two concentric rings: a band's width plus the see-through gap.
    public var bandStride: Double { slotSize + (2 * Self.platterMargin + Self.bandGap) * scale }
    public var hasSecondRing: Bool { outerTrackRadius != nil }
    /// The (first) track: content-fitted, or fixed inside the second ring.
    public var trackRadius: Double {
        if let outerTrackRadius { return max(minTrackRadius, outerTrackRadius - bandStride) }
        return max(minTrackRadius, units * pitch / (2 * .pi))
    }
    public var secondTrackRadius: Double? { hasSecondRing ? trackRadius + bandStride : nil }
    public var outerBandInnerRadius: Double { trackRadius - slotSize / 2 - Self.platterMargin * scale }
    /// Outer edge of the first band (the platter's edge when there is no second ring).
    public var firstBandOuterRadius: Double { trackRadius + slotSize / 2 + Self.platterMargin * scale }
    public var secondBandInnerRadius: Double? {
        secondTrackRadius.map { $0 - slotSize / 2 - Self.platterMargin * scale }
    }
    public var platterRadius: Double { (secondTrackRadius ?? trackRadius) + slotSize / 2 + Self.platterMargin * scale }
    public var platterDiameter: Double { platterRadius * 2 }
    public var dividerInnerRadius: Double { dividerInnerRadius(onTrack: trackRadius) }
    public var dividerOuterRadius: Double { dividerOuterRadius(onTrack: trackRadius) }
    public func dividerInnerRadius(onTrack radius: Double) -> Double { radius - slotSize * Self.dividerReachInSlots }
    public func dividerOuterRadius(onTrack radius: Double) -> Double { radius + slotSize * Self.dividerReachInSlots }
    public var center: (x: Double, y: Double) { (platterRadius, platterRadius) }
    /// Edges of the glass, outermost first, as fractions of `platterRadius`: the second band's outer and inner
    /// edges (when there is one), the first band's outer and inner edges, then the hub's edge (a disc).
    /// Drawn with alternating winding.
    public var glassEdges: [Double] {
        guard platterRadius > 0 else { return [] }
        var edges = [platterRadius]
        if let inner = secondBandInnerRadius { edges += [inner, firstBandOuterRadius] }
        edges += [outerBandInnerRadius, hubRadius]
        return edges.map { $0 / platterRadius }
    }

    // MARK: Capacity ("ring full")
    /// Most slot units a track of `radius` holds at the Dock pitch (floor).
    public static func capacity(trackRadius radius: Double, slotSize: Double) -> Int {
        let pitch = RingGeometry(units: 0, slotSize: slotSize, hasInnerRing: false).pitch
        guard radius.isFinite, radius > 0 else { return 0 }
        return Int((radius * 2 * .pi / pitch).rounded(.down))
    }

    /// Track radius whose platter has radius `maxPlatterRadius`.
    public static func trackRadius(maxPlatterRadius: Double, slotSize: Double) -> Double {
        let g = RingGeometry(units: 0, slotSize: slotSize, hasInnerRing: false)
        return maxPlatterRadius - g.slotSize / 2 - platterMargin * g.scale
    }

    /// Most track units a single ring holds without its platter exceeding `maxPlatterRadius`. A ring never
    /// shrinks below its minimum track, so the result is at least what that holds.
    public static func capacity(
        maxPlatterRadius: Double, slotSize: Double, hasInnerRing: Bool, innerCount: Int = 0
    ) -> Int {
        let g = RingGeometry(units: 0, slotSize: slotSize, hasInnerRing: hasInnerRing, innerCount: innerCount)
        let track = max(g.minTrackRadius, trackRadius(maxPlatterRadius: maxPlatterRadius, slotSize: slotSize))
        return capacity(trackRadius: track, slotSize: slotSize)
    }

    /// Angle of one slot unit on the track (0 when empty).
    public var stepAngle: Double { units > 0 ? 360 / units : 0 }

    /// Degrees subtended on the track by an arc of `length` points.
    public func angle(forArc length: Double) -> Double { angle(forArc: length, onTrack: trackRadius) }

    public func angle(forArc length: Double, onTrack radius: Double) -> Double {
        radius > 0 ? length / radius * 180 / .pi : 0
    }
}

extension RingGeometry {
    /// Reads `SettingsKey.iconSize`, clamped; missing → `defaultSlot`.
    public static func loadSlotSize(from defaults: UserDefaults = .standard) -> Double {
        clampedSlot(defaults.object(forKey: SettingsKey.iconSize) as? Double ?? defaultSlot)
    }
}
