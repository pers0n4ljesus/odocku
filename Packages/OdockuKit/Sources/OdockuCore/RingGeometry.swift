import Foundation

/// Content-fitted ring geometry (user decision 2026-12-08). The track is as small as the items allow,
/// like the Dock's length. All ratios are named constants here: this type is the geometry spec.
///
/// The glass is concentric bands, never a disc (user decision 2026-12-08): an outer band carrying the
/// track, an optional inner band carrying the inner items, and the hub disc, with see-through gaps between.
/// Lengths are points; small constants are authored for a 48pt slot and scale with `slotSize`.
public struct RingGeometry: Sendable, Equatable {
    // MARK: Spec (authored at `referenceSlot`)
    public static let referenceSlot: Double = 48
    public static let minSlot: Double = 36
    public static let maxSlot: Double = 72
    /// The Dock's default `tilesize` when the preference is missing.
    public static let defaultSlot: Double = 48
    public static let itemGap: Double = 6
    public static let hubDiameterInSlots: Double = 1.75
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

    public init(units: Double, slotSize: Double, hasInnerRing: Bool) {
        self.units = max(0, units)
        self.slotSize = Self.clampedSlot(slotSize)
        self.hasInnerRing = hasInnerRing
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
        innerBandInnerRadius + Self.innerBandPadding * scale + innerItemDiameter / 2
    }
    public var innerBandOuterRadius: Double {
        innerItemRadius + innerItemDiameter / 2 + Self.innerBandPadding * scale
    }
    public var minTrackRadius: Double {
        (hasInnerRing ? innerBandOuterRadius : hubRadius) + Self.bandGap * scale + Self.platterMargin * scale
            + slotSize / 2
    }
    public var trackRadius: Double { max(minTrackRadius, units * pitch / (2 * .pi)) }
    public var outerBandInnerRadius: Double { trackRadius - slotSize / 2 - Self.platterMargin * scale }
    public var platterRadius: Double { trackRadius + slotSize / 2 + Self.platterMargin * scale }
    public var platterDiameter: Double { platterRadius * 2 }
    public var dividerInnerRadius: Double { trackRadius - slotSize * Self.dividerReachInSlots }
    public var dividerOuterRadius: Double { trackRadius + slotSize * Self.dividerReachInSlots }
    public var center: (x: Double, y: Double) { (platterRadius, platterRadius) }
    /// Edges of the glass bands, outermost first, as fractions of `platterRadius`: alternately an outer
    /// edge and an inner edge, ending with the hub's edge (a disc). Drawn with alternating winding.
    public var glassEdges: [Double] {
        guard platterRadius > 0 else { return [] }
        let radii =
            [platterRadius, outerBandInnerRadius]
            + (hasInnerRing ? [innerBandOuterRadius, innerBandInnerRadius] : []) + [hubRadius]
        return radii.map { $0 / platterRadius }
    }

    /// Angle of one slot unit on the track (0 when empty).
    public var stepAngle: Double { units > 0 ? 360 / units : 0 }

    /// Degrees subtended on the track by an arc of `length` points.
    public func angle(forArc length: Double) -> Double {
        trackRadius > 0 ? length / trackRadius * 180 / .pi : 0
    }
}
