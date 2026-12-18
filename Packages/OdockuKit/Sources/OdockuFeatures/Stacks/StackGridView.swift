import CoreGraphics
import OdockuCore
import OdockuDesign
import SwiftUI

/// The grid: one glass panel beside the ring with a scrollable grid of icons and names, and an Open in
/// Finder button in its top corner. The panel slides in by its real position; only the content fades.
struct StackGridView: View {
    let target: StackController.Target
    let thumbnails: [URL: CGImage]
    let selectedURL: URL?
    let hasClipboardFiles: Bool
    let stackIconSize: Double
    let actions: StackActions

    @State private var shown = RingMotion.reduceMotion
    @State private var hovered: URL?
    @State private var dropTargetedURL: URL?
    @State private var isPanelDropTargeted = false
    private typealias S = GlassTokens.Stack

    var body: some View {
        let p = target.placement
        let iconSize = CGFloat(stackIconSize)
        let cellMetrics = StackExplorerShortcuts.cellSize(forIconSize: stackIconSize)
        let cellWidth = CGFloat(cellMetrics.width)
        let cellHeight = CGFloat(cellMetrics.height)
        let innerWidth = max(cellWidth, p.width - 2 * S.gridPadding)
        let columns = StackGridLayout.columns(forWidth: Double(innerWidth), cellWidth: cellMetrics.width)
        let scrollHeight = max(S.gridEmptyHeight, p.height - 2 * S.gridPadding - S.gridHeaderHeight)
        let slide = (p.side == .trailing ? -1 : 1) * S.slideDistance
        VStack(spacing: 0) {
            StackExplorerHeaderView(navigation: target.navigation, actions: actions)
            if !target.entries.isEmpty {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVGrid(
                            columns: Array(
                                repeating: GridItem(.fixed(cellWidth), spacing: 0), count: columns),
                            alignment: .leading,
                            spacing: 0
                        ) {
                            ForEach(target.entries) { entry in
                                cell(entry, iconSize: iconSize, cellSize: CGSize(width: cellWidth, height: cellHeight))
                                    .id(entry.url)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                    .id(target.folder)
                    .scrollIndicators(.never)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .frame(height: scrollHeight)
                    .onChange(of: selectedURL) { _, url in
                        guard let url else { return }
                        withAnimation(S.spring) { proxy.scrollTo(url) }
                    }
                }
            } else {
                VStack(spacing: S.emptySpacing) {
                    Image(systemName: "folder")
                        .font(.system(size: S.emptyIconSize))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                    Text("This folder is empty")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: scrollHeight)
            }
        }
        .padding(S.gridPadding)
        .frame(width: p.width, height: p.height)
        .ringSurface(.regular, in: RoundedRectangle(cornerRadius: S.gridCorner, style: .continuous))
        .overlay(alignment: p.side == .leading ? .bottomLeading : .bottomTrailing) {
            StackResizeHandle(currentSize: CGSize(width: p.width, height: p.height), side: p.side) { size in
                actions.onResizeStack(size)
            }
            .padding(S.gridPadding * 0.5)
        }
        .overlay {
            if isPanelDropTargeted {
                RoundedRectangle(cornerRadius: S.gridCorner, style: .continuous)
                    .strokeBorder(Color.accentColor, lineWidth: S.dropStrokeWidth)
            }
        }
        .contentShape(Rectangle())
        .onHover { inside in
            if inside { actions.onActivate() }
        }
        .onTapGesture { actions.onActivate() }  // taps on the panel's gaps activate this stack and don't dismiss
        .dropDestination(for: URL.self) { urls, _ in
            actions.onDropInto(urls, target.folder)
        } isTargeted: { targeted in
            isPanelDropTargeted = targeted
        }
        .contextMenu {
            StackContextMenu.folderItems(
                for: target.folder, actions: actions, hasClipboardFiles: hasClipboardFiles)
        }
        .position(x: p.x + p.width / 2 + (shown ? 0 : slide), y: p.y + p.height / 2)
        .animation(S.spring, value: shown)
        .onAppear { shown = true }
        .onChange(of: target.folder) { _, _ in
            hovered = nil
            dropTargetedURL = nil
        }
    }

    private func cell(_ entry: StackEntry, iconSize: CGFloat, cellSize: CGSize) -> some View {
        let isHighlighted = selectedURL == entry.url || dropTargetedURL == entry.url
        let base = VStack(spacing: 4) {
            StackEntryIconView(url: entry.url, thumbnail: thumbnails[entry.url], iconSize: iconSize)
                .scaleEffect(hovered == entry.url || dropTargetedURL == entry.url ? S.hoverScale : 1)
                .animation(S.spring, value: hovered)
                .animation(S.spring, value: dropTargetedURL)
            Text(entry.name).font(.caption).lineLimit(2).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
        .frame(width: cellSize.width, height: cellSize.height, alignment: .top)
        .background {
            if isHighlighted {
                RoundedRectangle(cornerRadius: S.selectionCorner, style: .continuous)
                    .fill(Color.accentColor.opacity(S.selectionFillOpacity))
                    .overlay {
                        RoundedRectangle(cornerRadius: S.selectionCorner, style: .continuous)
                            .strokeBorder(Color.accentColor, lineWidth: S.selectionStrokeWidth)
                    }
            }
        }
        .contentShape(Rectangle())
        .onHover { inside in
            let next = inside ? entry.url : (hovered == entry.url ? nil : hovered)
            hovered = next
            actions.onHoverEntry(next)
        }
        .overlay {
            StackFileDragSource(
                url: entry.url,
                onTap: {
                    if entry.isDirectory {
                        actions.onNavigate(entry.url)
                    } else {
                        actions.onOpen(entry.url)
                    }
                },
                onDragBegan: actions.onFileDragBegan,
                onDragEnded: actions.onFileDragEnded
            )
        }
        .contextMenu {
            StackContextMenu.entryItems(for: entry, actions: actions, hasClipboardFiles: hasClipboardFiles)
        }
        .accessibilityLabel(entry.name)
        .accessibilityAddTraits(.isButton)

        return applySubfolderDrop(to: base, entry: entry)
    }

    @ViewBuilder
    private func applySubfolderDrop<Content: View>(to content: Content, entry: StackEntry) -> some View {
        if entry.isDirectory {
            content.dropDestination(for: URL.self) { urls, _ in
                actions.onDropInto(urls, entry.url)
            } isTargeted: { targeted in
                if targeted {
                    dropTargetedURL = entry.url
                } else if dropTargetedURL == entry.url {
                    dropTargetedURL = nil
                }
            }
        } else {
            content
        }
    }
}
