import Foundation

/// Splits the outer entries when the ring is "full" (its platter wouldn't fit the screen). Pure.
///
/// The fixed tail (the divider before it, inner-off items, the Bin) always stays on the first ring, and on
/// every page. Only app entries overflow. Dividers never start or end a chunk.
public struct RingOverflow: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// Everything fits: exactly today's single content-fitted ring.
        case single
        /// Pages of apps, each shown with the tail on a full-size ring.
        case pages
        /// A concentric second ring holds the overflow; it pages too if even it overflows.
        case secondRing
    }

    public let kind: Kind
    public let tail: [RingEntry]
    /// `.secondRing`: the apps kept on the first ring.
    public let firstApps: [RingEntry]
    /// `.pages`: the app chunks. `.secondRing`: the chunks of the second ring.
    public let chunks: [[RingEntry]]
    /// Units the first ring is spaced over (`.pages`, `.secondRing`).
    public let capacity: Int
    /// Units the second ring is spaced over (`.secondRing`).
    public let secondCapacity: Int
    /// `.secondRing`: radius of the second ring's track.
    public let secondTrackRadius: Double

    public var pageCount: Int { max(1, chunks.count) }

    public func clamped(page: Int) -> Int { min(max(page, 0), pageCount - 1) }

    /// Entries of the first ring while `page` is showing.
    public func firstRingEntries(page: Int, all: [RingEntry]) -> [RingEntry] {
        switch kind {
        case .single: return all
        case .pages: return (chunks.isEmpty ? [] : chunks[clamped(page: page)]) + tail
        case .secondRing: return firstApps + tail
        }
    }

    /// Entries of the second ring while `page` is showing (empty unless `.secondRing`).
    public func secondRingEntries(page: Int) -> [RingEntry] {
        kind == .secondRing && !chunks.isEmpty ? chunks[clamped(page: page)] : []
    }

    public static func plan(
        appEntries: [RingEntry], tail: [RingEntry], mode: RingFullMode, slotSize: Double, hasInnerRing: Bool,
        maxPlatterRadius: Double?, innerCount: Int = 0
    ) -> RingOverflow {
        func make(
            _ kind: Kind, first: [RingEntry] = [], chunks: [[RingEntry]] = [], capacity: Int = 0,
            second: Int = 0, secondTrack: Double = 0
        ) -> RingOverflow {
            RingOverflow(
                kind: kind, tail: tail, firstApps: first, chunks: chunks, capacity: capacity,
                secondCapacity: second, secondTrackRadius: secondTrack)
        }
        guard let maxPlatterRadius, maxPlatterRadius.isFinite, maxPlatterRadius > 0 else { return make(.single) }
        let capacity = RingGeometry.capacity(
            maxPlatterRadius: maxPlatterRadius, slotSize: slotSize, hasInnerRing: hasInnerRing,
            innerCount: innerCount)
        guard RingLayout.units(appEntries + tail) > Double(capacity) + epsilon else { return make(.single) }
        let tailUnits = RingLayout.units(tail)

        if mode == .secondRing {
            let probe = RingGeometry(
                units: 0, slotSize: slotSize, hasInnerRing: hasInnerRing, innerCount: innerCount)
            let second = RingGeometry.trackRadius(maxPlatterRadius: maxPlatterRadius, slotSize: slotSize)
            let first = second - probe.bandStride
            // On a screen too small for two rings the first would shrink below its minimum: page instead.
            if first >= probe.minTrackRadius {
                let firstCapacity = RingGeometry.capacity(trackRadius: first, slotSize: slotSize)
                let secondCapacity = RingGeometry.capacity(trackRadius: second, slotSize: slotSize)
                let parts = fill(
                    appEntries, first: max(1, Double(firstCapacity) - tailUnits), rest: Double(secondCapacity))
                return make(
                    .secondRing, first: parts[0], chunks: Array(parts.dropFirst()), capacity: firstCapacity,
                    second: secondCapacity, secondTrack: second)
            }
        }
        let room = max(1, Double(capacity) - tailUnits)
        return make(.pages, chunks: fill(appEntries, first: room, rest: room), capacity: capacity)
    }

    private static let epsilon = 1e-9

    /// Greedy chunks of at most `first` / `rest` units. Dividers never lead or trail a chunk. Never empty.
    static func fill(_ entries: [RingEntry], first: Double, rest: Double) -> [[RingEntry]] {
        var result: [[RingEntry]] = []
        var current: [RingEntry] = []
        var used = 0.0
        func flush() {
            while case .divider? = current.last { current.removeLast() }
            if !current.isEmpty { result.append(current) }
            current = []
            used = 0
        }
        for entry in entries {
            if current.isEmpty, case .divider = entry { continue }
            let span = RingLayout.units([entry])
            if !current.isEmpty, used + span > (result.isEmpty ? first : rest) + epsilon { flush() }
            if current.isEmpty, case .divider = entry { continue }
            current.append(entry)
            used += span
        }
        flush()
        return result.isEmpty ? [[]] : result
    }
}
