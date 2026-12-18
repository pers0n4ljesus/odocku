import CoreGraphics
import OdockuCore
import OdockuDesign
import SwiftUI

/// The fan: icons rise from the clicked item's centre line, curving away from the ring, each with a small
/// glass name capsule on its far side, and an Open in Finder chip at the top. Items open by animating their
/// real positions out of the anchor (glass is never scaled or faded); icons also fade in.
struct StackFanView: View {
    let target: StackController.Target
    let thumbnails: [URL: CGImage]
    let selectedURL: URL?
    let hasClipboardFiles: Bool
    let actions: StackActions

    @State private var shown = RingMotion.reduceMotion
    @State private var hovered: Int?
    @State private var dropTargetedURL: URL?
    @State private var isChipDropTargeted = false
    private typealias S = GlassTokens.Stack

    var body: some View {
        let p = target.placement
        let entries = target.visibleEntries
        let count = entries.count + 1
        let fan = StackFanLayout.layout(
            count: count, maxItems: S.maxFanItems, step: Double(S.fanStep), bow: Double(S.fanBow), side: p.side)
        let anchorY = StackFanLayout.anchorY(
            slotY: target.slotY, count: count, step: Double(S.fanStep), screenHeight: target.screenHeight,
            margin: Double(S.screenMargin))
        // The icon column hugs the edge facing the ring.
        let baseX = p.side == .trailing ? p.x + Double(S.iconSize / 2) : p.x + p.width - Double(S.iconSize / 2)
        GlassEffectContainer(spacing: 0) {
            ZStack {
                ForEach(fan.items, id: \.index) { item in
                    let isChip = item.index == entries.count
                    entryView(entries, item.index, isChip: isChip, labelSide: fan.labelSide)
                        .position(x: baseX + (shown ? item.dx : 0), y: anchorY + (shown ? item.dy : 0))
                        .animation(S.spring.delay(Double(item.index) * S.staggerDelay), value: shown)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { shown = true }
        .onChange(of: target.folder) { _, _ in
            hovered = nil
            dropTargetedURL = nil
        }
    }

    @ViewBuilder
    private func entryView(_ entries: [StackEntry], _ index: Int, isChip: Bool, labelSide: PreviewPanelLayout.Side)
        -> some View
    {
        let alignment: Alignment = labelSide == .trailing ? .leading : .trailing
        let shift = (S.iconSize + S.labelGap) * (labelSide == .trailing ? 1 : -1)
        let entry = isChip ? nil : entries[index]
        let isHighlighted = entry != nil && (selectedURL == entry?.url || dropTargetedURL == entry?.url)
        let base = Group {
            if let entry {
                StackEntryIconView(url: entry.url, thumbnail: thumbnails[entry.url])
                    .overlay {
                        if isHighlighted {
                            RoundedRectangle(cornerRadius: S.selectionCorner, style: .continuous)
                                .strokeBorder(Color.accentColor, lineWidth: S.selectionStrokeWidth)
                        }
                    }
            } else {
                Image(systemName: "folder").font(.system(size: S.iconSize * 0.42))
                    .foregroundStyle(.primary)
                    .frame(width: S.iconSize, height: S.iconSize)
                    .ringSurface(.regular, in: .circle)
                    .overlay {
                        if isChipDropTargeted {
                            Circle().strokeBorder(Color.accentColor, lineWidth: S.dropStrokeWidth)
                        }
                    }
            }
        }
        .frame(width: S.iconSize, height: S.iconSize)
        // Only the icons fade and scale; the chip and the name capsules are glass and just move.
        .opacity(entry == nil || shown ? 1 : 0)
        .scaleEffect(
            (entry != nil && (hovered == index || isHighlighted)) || (entry == nil && isChipDropTargeted)
                ? S.hoverScale : 1
        )
        .animation(S.spring, value: hovered)
        .animation(S.spring, value: isHighlighted)
        .animation(S.spring, value: isChipDropTargeted)
        .overlay(alignment: alignment) {
            if let entry {
                Text(entry.name)
                    .font(.callout)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .opacity(shown ? 1 : 0)
                    .frame(maxWidth: S.labelMaxWidth - 2 * S.labelHPadding)
                    .fixedSize()
                    .padding(.horizontal, S.labelHPadding)
                    .padding(.vertical, S.labelVPadding)
                    .ringSurface(.regular, in: .capsule)
                    .overlay {
                        if isHighlighted {
                            Capsule().strokeBorder(Color.accentColor, lineWidth: S.selectionStrokeWidth)
                        }
                    }
                    .offset(x: shift)
            }
        }
        .contentShape(Rectangle())
        .onHover { inside in
            let nextIndex = inside ? index : (hovered == index ? nil : hovered)
            hovered = nextIndex
            if let nextIndex, nextIndex < entries.count {
                actions.onHoverEntry(entries[nextIndex].url)
            } else {
                actions.onHoverEntry(nil)
            }
        }
        .help(isChip ? "Open in Finder" : "")
        .accessibilityLabel(entry?.name ?? "Open in Finder")
        .accessibilityAddTraits(.isButton)

        applyInteractions(to: base, entry: entry)
            .overlay(alignment: alignment) {
                if isChip, !target.navigation.isAtRoot {
                    Button(action: actions.onGoBack) {
                        Label("Back", systemImage: "chevron.left")
                            .font(.callout)
                            .lineLimit(1)
                            .padding(.horizontal, S.labelHPadding)
                            .padding(.vertical, S.labelVPadding)
                            .ringSurface(.regular, in: .capsule)
                    }
                    .buttonStyle(.plain)
                    .help("Back (⌘[)")
                    .accessibilityLabel("Back")
                    .fixedSize()
                    .offset(x: shift)
                }
            }
    }

    @ViewBuilder
    private func applyInteractions<Content: View>(to content: Content, entry: StackEntry?) -> some View {
        if let entry {
            let draggable =
                content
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
            if entry.isDirectory {
                draggable.dropDestination(for: URL.self) { urls, _ in
                    actions.onDropInto(urls, entry.url)
                } isTargeted: { targeted in
                    if targeted {
                        dropTargetedURL = entry.url
                    } else if dropTargetedURL == entry.url {
                        dropTargetedURL = nil
                    }
                }
            } else {
                draggable
            }
        } else {
            content
                .onTapGesture { actions.onOpenFolder() }
                .dropDestination(for: URL.self) { urls, _ in
                    actions.onDropInto(urls, target.folder)
                } isTargeted: { targeted in
                    isChipDropTargeted = targeted
                }
                .contextMenu {
                    StackContextMenu.folderItems(
                        for: target.folder, actions: actions, hasClipboardFiles: hasClipboardFiles)
                }
        }
    }
}
