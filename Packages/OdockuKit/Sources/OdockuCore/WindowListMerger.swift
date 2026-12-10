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
        /// With Screen Recording (CG titles readable, "" when untitled) an untitled one is a panel or helper
        /// (Lightroom's side panels, a browser's popovers), not a window of its own.
        func keepUnmatchedOffscreen(_ record: CGWindowRecord) -> Bool {
            if record.isOnCurrentSpace == true && !appHidden { return false }
            if let title = record.title, title.isEmpty { return false }
            return record.isOnAnySpace ?? !(record.title ?? "").isEmpty
        }

        /// Kept only because they're off-screen on some Space, with no AX window behind them.
        var speculative = Set<UInt32>()
        /// Untitled in both CG and AX: maybe a panel drawn as a window of its own (AX may list it, too).
        var untitled = Set<UInt32>()
        for record in candidates {
            let match = takeAX(for: record)
            if match == nil && !record.isOnScreen {
                guard keepUnmatchedOffscreen(record) else { continue }
                speculative.insert(record.id)
            }
            let isMinimized = match?.isMinimized ?? false
            if !isMinimized, (match?.title ?? "").isEmpty, (record.title ?? "").isEmpty { untitled.insert(record.id) }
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
        // A browser in full screen leaves a same-titled, same-sized copy off-screen: show the real window once.
        let confirmed = Set((current + otherSpaces + minimized).filter { !speculative.contains($0.id) }
            .map { DuplicateKey(title: $0.title, frame: $0.frame) })
        func isCopy(_ window: WindowInfo) -> Bool {
            speculative.contains(window.id) && confirmed.contains(DuplicateKey(title: window.title, frame: window.frame))
        }
        // Apps like Lightroom draw their side panels and toolbars as separate untitled windows on top of the
        // main one. Such a window lying inside (and smaller than) another listed window is part of it.
        let all = current + otherSpaces + minimized
        let hosts = all.filter { !untitled.contains($0.id) }
        func isPanel(_ window: WindowInfo) -> Bool {
            untitled.contains(window.id) && hosts.contains {
                $0.id != window.id && $0.frame != window.frame && $0.frame.contains(window.frame)
            }
        }
        return all.filter { !isCopy($0) && !isPanel($0) }
    }

    private struct DuplicateKey: Hashable {
        let title: String
        let frame: WindowFrame
    }
}
