import CoreGraphics
import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Manages one or more open folder stacks (Downloads, Documents, Applications, custom folders) beside the ring:
/// reads folders off the main thread, places stacks non-overlapping around the ring, and drops stale reads.
@MainActor
@Observable
final class StackController {
    var targets: [Target] = []
    var activeTargetID: String?
    var thumbnails: [URL: CGImage] = [:]
    var hoveredEntryURL: URL?
    var quickLookEntry: StackEntry?
    var quickLookPlacement: StackQuickLookLayout.Placement?
    var quickLookTargetID: String?
    var quickLookZoom: Double = StackQuickLookLayout.defaultZoom
    var quickLookCustomSize: CGSize?
    var stackIconSize: Double = StackExplorerShortcuts.loadIconSize()
    /// Cached once on stack open/reload/copy so context menus don't run pasteboard IPC in view bodies.
    var hasClipboardFiles = false
    @ObservationIgnored var session: () -> Int = { 0 }
    @ObservationIgnored var onList: (ListRequest) -> Void = { _ in }
    /// Called with the area (overlay coordinates) a fan or grid will cover, just before it is shown.
    @ObservationIgnored var onShow: (CGRect) -> Void = { _ in }
    /// Called when probing folder access blocks long enough to indicate macOS is showing the TCC prompt.
    @ObservationIgnored var onPermissionPrompt: () -> Void = {}
    /// Overlay-local (y down), set when the ring opens.
    @ObservationIgnored private(set) var ringCenter = CGPoint.zero
    @ObservationIgnored var screenSize = CGSize.zero
    @ObservationIgnored var platterRadius = 0.0
    @ObservationIgnored var scale = 2.0
    @ObservationIgnored var pendingItems: Set<String> = []
    /// Bumped on `closeAll()` / `configure()`: any read from a prior session is dropped.
    @ObservationIgnored var sessionGeneration = 0
    @ObservationIgnored var targetGenerations: [String: Int] = [:]
    @ObservationIgnored var targetTasks: [String: Task<Void, Never>] = [:]
    @ObservationIgnored var targetReloadTasks: [String: Task<Void, Never>] = [:]
    @ObservationIgnored var targetThumbnailTasks: [String: Task<Void, Never>] = [:]
    @ObservationIgnored var thumbnailLRU = ByteBudgetLRU<URL>(budget: StackThumbnailPolicy.cacheByteBudget)
    @ObservationIgnored let reader: any FolderContentsReading
    @ObservationIgnored let fileThumbnails: any FileThumbnailService

    typealias S = GlassTokens.Stack

    init(
        reader: any FolderContentsReading = LiveFolderContentsReader(),
        fileThumbnails: any FileThumbnailService = LiveFileThumbnailService()
    ) {
        self.reader = reader
        self.fileThumbnails = fileThumbnails
    }

    var activeTarget: Target? {
        targets.first(where: { $0.id == activeTargetID }) ?? targets.last
    }
    var openItemIDs: Set<String> { Set(targets.map(\.id)) }
    var isOpen: Bool { !targets.isEmpty || !pendingItems.isEmpty }
    var activeEntryURL: URL? { quickLookEntry?.url ?? hoveredEntryURL }

    func configure(ringCenter: CGPoint, screenSize: CGSize, scale: Double = 2) {
        closeAll()
        self.ringCenter = ringCenter
        self.screenSize = screenSize
        self.scale = scale
        self.stackIconSize = StackExplorerShortcuts.loadIconSize()
    }

    func adjustThumbnailSize(by delta: Double) {
        setThumbnailSize(stackIconSize + delta)
    }

    func resetThumbnailSize() {
        setThumbnailSize(StackExplorerShortcuts.defaultIconSize)
    }

    private func setThumbnailSize(_ targetSize: Double) {
        let clamped = StackExplorerShortcuts.clampedIconSize(targetSize)
        guard clamped != stackIconSize else { return }
        stackIconSize = clamped
        StackExplorerShortcuts.saveIconSize(clamped)
        guard StackThumbnailPolicy.loadEnabled() else { return }
        let sessionToken = sessionGeneration
        for target in targets where !target.permissionDenied {
            let targetToken = targetGenerations[target.id] ?? 0
            loadThumbnails(for: target, targetToken: targetToken, sessionToken: sessionToken, forceReload: true)
        }
    }

    func refreshClipboardStatus() {
        hasClipboardFiles = FileClipboard.hasFileURLs()
    }

    func close() {
        closeAll()
    }

    func closeAll() {
        sessionGeneration &+= 1
        targetGenerations.removeAll()
        for task in targetTasks.values { task.cancel() }
        targetTasks.removeAll()
        for task in targetReloadTasks.values { task.cancel() }
        targetReloadTasks.removeAll()
        for task in targetThumbnailTasks.values { task.cancel() }
        targetThumbnailTasks.removeAll()
        pendingItems.removeAll()
        thumbnails = [:]
        thumbnailLRU.removeAll()
        hoveredEntryURL = nil
        closeQuickLook()
        quickLookCustomSize = nil
        activeTargetID = nil
        targets = []
    }

    func close(id: String) {
        bumpGeneration(for: id)
        targetTasks.removeValue(forKey: id)?.cancel()
        targetReloadTasks.removeValue(forKey: id)?.cancel()
        targetThumbnailTasks.removeValue(forKey: id)?.cancel()
        pendingItems.remove(id)
        targets.removeAll { $0.id == id }
        if quickLookTargetID == id {
            closeQuickLook()
        }
        if activeTargetID == id {
            activeTargetID = targets.last?.id
        }
        pruneOrphanedState()
    }

    func closeTop() {
        if let id = activeTarget?.id {
            close(id: id)
        } else {
            closeAll()
        }
    }

    /// Click on a folder item: toggles only that folder stack while leaving other open stacks intact.
    func toggle(
        item: InnerItem, folder: URL, extraFolders: [URL] = [], slot: (centre: CGPoint, halfExtent: Double),
        platterRadius: Double,
        style: StackViewStyle = .load()
    ) {
        let id = item.id
        if targets.contains(where: { $0.id == id }) || pendingItems.contains(id) {
            close(id: id)
            return
        }
        pendingItems.insert(id)
        let sessionToken = sessionGeneration
        let targetToken = bumpGeneration(for: id)
        targetTasks[id]?.cancel()
        targetTasks[id] = Task { [weak self, reader] in
            let promptTimer = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(S.tccPromptDismissDelay))
                guard !Task.isCancelled, let self,
                    self.isCurrent(sessionToken: sessionToken, targetID: id, targetToken: targetToken)
                else { return }
                self.onPermissionPrompt()
            }
            let status = await reader.probeAccess(of: folder)
            promptTimer.cancel()
            guard !Task.isCancelled, let self,
                self.isCurrent(sessionToken: sessionToken, targetID: id, targetToken: targetToken)
            else { return }
            if status == .denied {
                self.pendingItems.remove(id)
                self.targetTasks.removeValue(forKey: id)
                self.present(
                    item, folder, extraFolders, [], style, slot, platterRadius,
                    permissionDenied: true, sessionToken: sessionToken, targetToken: targetToken)
                return
            }
            switch await Self.readEntries(reader: reader, item: item, folder: folder, extraFolders: extraFolders) {
            case .permissionDenied:
                guard !Task.isCancelled,
                    self.isCurrent(sessionToken: sessionToken, targetID: id, targetToken: targetToken)
                else { return }
                self.pendingItems.remove(id)
                self.targetTasks.removeValue(forKey: id)
                self.present(
                    item, folder, extraFolders, [], style, slot, platterRadius,
                    permissionDenied: true, sessionToken: sessionToken, targetToken: targetToken)
            case .entries(let entries):
                guard !Task.isCancelled,
                    self.isCurrent(sessionToken: sessionToken, targetID: id, targetToken: targetToken)
                else { return }
                self.pendingItems.remove(id)
                self.targetTasks.removeValue(forKey: id)
                self.present(
                    item, folder, extraFolders, entries, style, slot, platterRadius,
                    permissionDenied: false, sessionToken: sessionToken, targetToken: targetToken)
            }
        }
    }

    private func present(
        _ item: InnerItem, _ folder: URL, _ extraFolders: [URL], _ all: [StackEntry], _ style: StackViewStyle,
        _ slot: (centre: CGPoint, halfExtent: Double), _ platterRadius: Double,
        permissionDenied: Bool = false, sessionToken: Int, targetToken: Int
    ) {
        let navigation = FolderNavigation(rootFolder: folder, rootName: item.displayName)
        if style == .list {
            let next = buildTarget(
                item: item, navigation: navigation, extraFolders: extraFolders, entries: all, style: style, slot: slot,
                platterRadius: platterRadius, permissionDenied: permissionDenied, anchoredTo: nil)
            onList(
                ListRequest(
                    folder: folder, entries: all, point: CGPoint(x: next.placement.x, y: next.placement.y),
                    permissionDenied: permissionDenied))
            return
        }
        if targets.count >= MultiStackLayout.maxOpenStacks {
            if let evictID = targets.first(where: { $0.id != activeTargetID })?.id ?? targets.first?.id {
                close(id: evictID)
            }
        }
        let next = buildTarget(
            item: item, navigation: navigation, extraFolders: extraFolders, entries: all, style: style, slot: slot,
            platterRadius: platterRadius, permissionDenied: permissionDenied, anchoredTo: nil)
        self.platterRadius = platterRadius
        refreshClipboardStatus()
        onShow(Self.area(of: next))
        targets.append(next)
        activeTargetID = next.id
        if !permissionDenied, StackThumbnailPolicy.loadEnabled() {
            loadThumbnails(for: next, targetToken: targetToken, sessionToken: sessionToken)
        }
    }

    /// Scroll wheel over an open fan with more entries than fit: moves the window by `step` entries.
    func scrollFan(id: String, by step: Int) {
        guard let index = targetIndex(for: id), targets[index].canScroll else { return }
        var next = targets[index]
        let offset = min(max(next.offset + step, 0), next.entries.count - next.visibleCount)
        guard offset != next.offset else { return }
        next.offset = offset
        hoveredEntryURL = nil
        activeTargetID = id
        targets[index] = next
    }

    @discardableResult
    func bumpGeneration(for id: String) -> Int {
        let next = (targetGenerations[id] ?? 0) &+ 1
        targetGenerations[id] = next
        return next
    }

    func isCurrent(sessionToken: Int, targetID: String, targetToken: Int) -> Bool {
        sessionGeneration == sessionToken && targetGenerations[targetID] == targetToken
    }

    func target(for id: String) -> Target? {
        targets.first { $0.id == id }
    }

    func targetIndex(for id: String) -> Int? {
        targets.firstIndex { $0.id == id }
    }

    func storeThumbnail(_ image: CGImage, for url: URL) {
        let rawBytes = image.bytesPerRow * image.height
        let cost =
            rawBytes > 0 ? rawBytes : StackThumbnailPolicy.estimatedBytes(width: image.width, height: image.height)
        thumbnails[url] = image
        for evicted in thumbnailLRU.insert(url, cost: cost) {
            thumbnails[evicted] = nil
        }
    }

    func pruneOrphanedState() {
        if targets.isEmpty {
            thumbnails = [:]
            thumbnailLRU.removeAll()
            hoveredEntryURL = nil
            return
        }
        let validURLs = Set(targets.flatMap { $0.entries.map(\.url) })
        for url in thumbnails.keys where !validURLs.contains(url) {
            thumbnails[url] = nil
            thumbnailLRU.remove(url)
        }
        if let hovered = hoveredEntryURL, !validURLs.contains(hovered) {
            hoveredEntryURL = nil
        }
    }
}
