import Foundation

/// Merges the CoreGraphics window list (existence, front-to-back order) with an app's AX windows
/// (titles, minimised state) into `WindowInfo`s. Pure; the system layer only gathers the records.
public enum WindowListMerger {
    /// Windows smaller than this (points, either side) are helpers, not user windows.
    public static let minWindowSide: Double = 50

    public static func merge(
        cg: [CGWindowRecord], ax: [AXWindowRecord], appHidden: Bool, appID: String, appName: String, pid: Int32 = 0
    ) -> [WindowInfo] {
        var seen = Set<UInt32>()
        let candidates = cg.filter { record in
            record.layer == 0 && record.alpha > 0
                && record.frame.width >= minWindowSide && record.frame.height >= minWindowSide
                && seen.insert(record.id).inserted
        }

        var unmatchedAX = Array(ax.enumerated())
        func takeAX(for record: CGWindowRecord) -> AXWindowRecord? {
            let index = unmatchedAX.firstIndex { $0.element.id == record.id }
                ?? unmatchedAX.firstIndex {
                    $0.element.id == nil && $0.element.frame == record.frame
                        && !$0.element.title.isEmpty && $0.element.title == record.title
                }
            return index.map { unmatchedAX.remove(at: $0).element }
        }

        var current: [WindowInfo] = []
        var otherSpaces: [WindowInfo] = []
        var minimized: [WindowInfo] = []
        func info(
            id: UInt32, title: String, frame: WindowFrame, minimized: Bool, onSpace: Bool, axTitle: String
        ) -> WindowInfo {
            WindowInfo(
                id: id, pid: pid, appID: appID, title: title.isEmpty ? appName : title, frame: frame,
                isMinimized: minimized, isOnCurrentSpace: onSpace, isAppHidden: appHidden, axTitle: axTitle)
        }
        /// Off-screen windows AX doesn't list: keep only real windows on some other Space. One on a Space that is
        /// showing is ordered out (AX would list it otherwise), unless the app is hidden. Without the Space
        /// lookup, fall back to "has a CG title" (needs Screen Recording).
        func keepUnmatchedOffscreen(_ record: CGWindowRecord) -> Bool {
            if record.isOnCurrentSpace == true && !appHidden { return false }
            return record.isOnAnySpace ?? !(record.title ?? "").isEmpty
        }

        for record in candidates {
            let match = takeAX(for: record)
            if match == nil && !record.isOnScreen && !keepUnmatchedOffscreen(record) { continue }
            let isMinimized = match?.isMinimized ?? false
            let title = match.flatMap { $0.title.isEmpty ? nil : $0.title } ?? record.title ?? ""
            // Minimised and hidden windows live on no Space of their own, so they are not "other Space".
            let onSpace = record.isOnScreen || isMinimized || appHidden
            let window = info(
                id: record.id, title: title, frame: record.frame, minimized: isMinimized, onSpace: onSpace,
                axTitle: match?.title ?? "")
            if isMinimized { minimized.append(window) } else if onSpace { current.append(window) } else { otherSpaces.append(window) }
        }

        // Minimised windows can be missing from CG altogether; AX still reports them.
        for (_, record) in unmatchedAX where record.isMinimized {
            guard let id = record.id, seen.insert(id).inserted, let frame = record.frame else { continue }
            minimized.append(info(
                id: id, title: record.title, frame: frame, minimized: true, onSpace: true, axTitle: record.title))
        }
        return current + otherSpaces + minimized
    }
}
