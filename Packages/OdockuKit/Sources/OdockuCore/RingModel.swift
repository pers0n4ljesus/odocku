import Foundation

/// Builds the ring's entries from pinned/recent/running inputs and settings.
/// Pure and synchronous. "Ring full" handling lives in `RingOverflow`.
public struct RingModel: Sendable, Equatable {
    public struct Options: Sendable, Equatable {
        public var showInnerRing: Bool
        public var innerItems: [InnerItem]
        public var showRecent: Bool
        public var recentLimit: Int
        /// Slot units a pinned│recent / recent│inner divider occupies.
        public var dividerSpan: Double

        public init(
            showInnerRing: Bool = true, innerItems: [InnerItem] = InnerItem.defaultEnabled,
            showRecent: Bool = true, recentLimit: Int = 3, dividerSpan: Double = 1
        ) {
            self.showInnerRing = showInnerRing
            self.innerItems = innerItems
            self.showRecent = showRecent
            self.recentLimit = recentLimit
            self.dividerSpan = dividerSpan
        }
    }

    public let pinned: [AppItem]
    public let recent: [AppItem]
    public let outerEntries: [RingEntry]
    public let innerEntries: [RingEntry]
    /// How many leading `outerEntries` are apps (and the divider between pinned and recent); the rest is the
    /// fixed tail: the divider, inner-off items and the Bin.
    public let appEntryCount: Int
    private let items: [String: RingItem]

    public init(pinned: [AppItem], recent: [AppItem], running: [AppItem], options: Options = .init()) {
        let runningIDs = Set(running.map(\.id))
        func flagged(_ app: AppItem) -> AppItem {
            var copy = app
            copy.isRunning = runningIDs.contains(app.id)
            return copy
        }

        var seen = Set<String>()
        let pinnedApps = pinned.filter { seen.insert($0.id).inserted }.map(flagged)

        var runningUnpinned: [AppItem] = []
        for app in running where seen.insert(app.id).inserted { runningUnpinned.append(flagged(app)) }

        var recentApps = runningUnpinned
        if options.showRecent {
            var extra: [AppItem] = []
            for app in recent where extra.count < max(0, options.recentLimit) && seen.insert(app.id).inserted {
                extra.append(flagged(app))
            }
            recentApps += extra
        }

        var lookup: [String: RingItem] = [:]
        pinnedApps.forEach { lookup[$0.id] = .app($0, section: .pinned) }
        recentApps.forEach { lookup[$0.id] = .app($0, section: .recent) }

        let enabled = Set(options.innerItems)
        var innerList = InnerItem.builtInFolderCases.filter(enabled.contains)
        var seenCustomIDs = Set<UUID>()
        var customCount = 0
        for item in options.innerItems {
            if case .custom(let folder) = item, customCount < CustomFolder.maxCount,
                seenCustomIDs.insert(folder.id).inserted
            {
                innerList.append(.custom(folder))
                customCount += 1
            }
        }
        if enabled.contains(.settings) { innerList.append(.settings) }
        innerList.forEach { lookup[$0.id] = .inner($0) }
        lookup["bin"] = .bin

        var outer: [RingEntry] = pinnedApps.map { .item(id: $0.id) }
        if !recentApps.isEmpty {
            if !outer.isEmpty { outer.append(.divider(span: options.dividerSpan)) }
            outer += recentApps.map { .item(id: $0.id) }
        }
        let appEntryCount = outer.count
        var inner: [RingEntry] = []
        if options.showInnerRing || innerList.isEmpty {
            inner = innerList.map { .item(id: $0.id) }
            // Apps end, then a hairline divider before the Bin.
            if !outer.isEmpty { outer.append(.divider(span: 0)) }
        } else {
            // Inner ring off: the Dock's right section (stacks, minimised) joins the ring,
            // and the Bin follows it with no divider, like Trash after the Dock's stacks.
            if !outer.isEmpty { outer.append(.divider(span: options.dividerSpan)) }
            outer += innerList.map { .item(id: $0.id) }
        }
        outer.append(.item(id: "bin"))

        self.pinned = pinnedApps
        self.recent = recentApps
        self.outerEntries = outer
        self.appEntryCount = appEntryCount
        self.innerEntries = inner
        self.items = lookup
    }

    public var appEntries: [RingEntry] { Array(outerEntries.prefix(appEntryCount)) }
    public var tailEntries: [RingEntry] { Array(outerEntries.dropFirst(appEntryCount)) }

    public func item(id: String) -> RingItem? { items[id] }
}
