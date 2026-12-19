import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// The ring's content (dividers, slots, inner items, hub). `RingOverlayView` positions it and draws
/// the glass bands behind it.
struct RingView: View {
    @Bindable var model: RingViewModel
    var openStackIDs: Set<String> = []
    /// Apps, inner items and the Bin.
    let onOpen: (RingItem) -> Void
    let onDismiss: () -> Void

    @State private var dropTargetedID: String?
    private typealias R = GlassTokens.Ring
    private var g: RingGeometry { model.geometry }
    private var slotSize: CGFloat { g.slotSize }

    var body: some View {
        // Crisp content on the glass bands (no glass inside glass).
        ZStack {
            // Slot content crossfades on a page change; the glass behind it never animates.
            ZStack { track(model.placements, offsets: model.slotOffsets, radius: g.trackRadius) }
                .id(model.firstRingContentID)
                .transition(.opacity)
            if let radius = g.secondTrackRadius {
                ZStack { track(model.secondPlacements, offsets: model.secondOffsets, radius: radius) }
                    .id(model.page)
                    .transition(.opacity)
            }

            ForEach(model.innerPlacements, id: \.self) { placement in
                if case .inner(let inner)? = model.item(for: placement) {
                    innerItem(inner, diameter: g.innerItemDiameter)
                        .position(point(placement, radius: g.innerItemRadius))
                }
            }

            if let drag = model.drag {
                RingDraggedIcon(drag: drag, slotSize: slotSize, popScale: model.popScale).zIndex(2)
            }

            if model.hasPages {
                RingPageDots(count: model.pageCount, current: model.page, platterDiameter: g.platterDiameter)
            }

            RingHubView(title: model.hubTitle, subtitle: model.hubSubtitle, geometry: g, gauges: model.gauges)
        }
        .frame(width: g.platterDiameter, height: g.platterDiameter)
        .coordinateSpace(.named(RingSlotDrag.space))
        .contentShape(.circle)  // clicks on the platter between slots don't count as empty space
        // Apps dragged in from Finder pin at the nearest slot. The Bin's own drop target nests inside and wins.
        .dropDestination(for: URL.self) { urls, location in model.dropFiles(urls, at: location) }
    }

    /// One outer track's dividers and slots, nudged by the hover/drag `offsets`.
    private func track(_ placements: [RingPlacement], offsets: [Double], radius: Double) -> some View {
        ForEach(Array(placements.enumerated()), id: \.element) { index, placement in
            let offset = offsets.indices.contains(index) ? offsets[index] : 0
            Group {
                switch placement.entry {
                case .divider:
                    // Rotating the full-platter frame swings the line along the arc about the centre.
                    RingDividerView(placement: placement, geometry: g, track: radius).rotationEffect(.degrees(offset))
                case .item:
                    if let item = model.item(for: placement) {
                        outerSlot(item, placement.rotated(by: offset), radius: radius)
                    }
                }
            }
            .animation(R.hoverSpring, value: offset)
        }
    }

    @ViewBuilder
    private func outerSlot(_ item: RingItem, _ placement: RingPlacement, radius: Double) -> some View {
        let outward = placement.unitVector
        Group {
            switch item {
            case .app(let app, let section):
                // Rasterised at the popped size so magnified icons stay sharp.
                slot(
                    id: app.id, name: app.name, isRunning: app.isRunning, badge: model.badges.labels[app.id],
                    outward: outward
                ) {
                    Image(nsImage: IconCache.shared.icon(for: app, pointSize: slotSize * model.popScale)).resizable()
                } action: {
                    onOpen(item)
                }
                .opacity(model.drag?.id == app.id ? R.dragOriginOpacity : section == .recent ? R.recentOpacity : 1)
                .modifier(RingSlotDrag(model: model, id: app.id))
            case .bin:
                let iconName = (model.binCount ?? 0) > 0 ? NSImage.trashFullName : NSImage.trashEmptyName
                slot(id: item.id, name: "Bin", isRunning: false, outward: outward) {
                    Image(nsImage: NSImage(named: iconName) ?? NSImage()).resizable()
                } action: {
                    onOpen(item)
                }
                .dropDestination(for: URL.self) { urls, _ in
                    model.onBinDrop?(urls) ?? false
                } isTargeted: { targeted in
                    // `.onHover` doesn't fire mid-drag: pop the Bin as the drop target instead.
                    if targeted {
                        model.hoveredID = item.id
                    } else if model.hoveredID == item.id {
                        model.hoveredID = nil
                    }
                }
            case .inner(let inner):
                // Inner ring off: built-ins use Finder's icon; custom folders keep their chosen SF Symbol + tint.
                let folderURL: URL? = if case .folder(let url) = inner.target() { url } else { nil }
                applyOuterFolderDrop(
                    to: slot(id: inner.id, name: inner.displayName, isRunning: false, outward: outward) {
                        if case .custom = inner {
                            RingSymbolChip(item: inner, diameter: slotSize)
                        } else {
                            switch inner.target() {
                            case .app(let url), .folder(let url):
                                Image(
                                    nsImage: IconCache.shared.icon(forFileAt: url, pointSize: slotSize * model.popScale)
                                )
                                .resizable()
                            case .settings, .unavailable:
                                RingSymbolChip(item: inner, diameter: slotSize)
                            }
                        }
                    } action: {
                        onOpen(item)
                    }
                    .overlay {
                        if dropTargetedID == inner.id {
                            Circle().strokeBorder(Color.accentColor, lineWidth: R.dropStrokeWidth)
                        } else if openStackIDs.contains(inner.id) {
                            Circle().strokeBorder(
                                Color.accentColor, lineWidth: GlassTokens.Stack.openIndicatorStrokeWidth)
                        }
                    },
                    id: inner.id,
                    folderURL: folderURL
                )
            }
        }
        .position(point(placement, radius: radius))
        .zIndex(model.hoveredID == item.id ? 1 : 0)  // popped icon draws over its neighbours
    }

    @ViewBuilder
    private func applyOuterFolderDrop<Content: View>(to content: Content, id: String, folderURL: URL?) -> some View {
        if let folderURL {
            content.dropDestination(for: URL.self) { urls, _ in
                model.onFolderDrop?(urls, folderURL) ?? false
            } isTargeted: { targeted in
                if targeted {
                    dropTargetedID = id
                    model.hoveredID = id
                } else {
                    if dropTargetedID == id { dropTargetedID = nil }
                    if model.hoveredID == id { model.hoveredID = nil }
                }
            }
        } else {
            content
        }
    }

    private func innerItem(_ inner: InnerItem, diameter: CGFloat) -> some View {
        let id = inner.id
        let folderURL: URL? = if case .folder(let url) = inner.target() { url } else { nil }
        return RingInnerItemView(
            item: inner, diameter: diameter, isHovered: model.hoveredID == id,
            isStackOpen: openStackIDs.contains(id),
            onHover: { model.hoverChanged($0, id: id) },
            onTap: { onOpen(.inner(inner)) },
            onDropFiles: folderURL.map { url in { urls in model.onFolderDrop?(urls, url) ?? false } },
            onDropTargeted: folderURL == nil
                ? nil
                : { targeted in
                    if targeted {
                        model.hoveredID = id
                    } else if model.hoveredID == id {
                        model.hoveredID = nil
                    }
                })
    }

    private func point(_ placement: RingPlacement, radius: Double) -> CGPoint {
        let p = RingLayout.point(for: placement, radius: radius, center: g.center)
        return CGPoint(x: p.x, y: p.y)
    }

    private func slot<Icon: View>(
        id: String, name: String, isRunning: Bool, badge: String? = nil, outward: (x: Double, y: Double),
        @ViewBuilder icon: () -> Icon, action: @escaping () -> Void
    ) -> some View {
        let hovered = model.hoveredID == id
        // Dock-style magnification: grow, keeping the inner edge on the track, so the icon pops past the rim.
        let lift = hovered ? model.popLift : 0
        return icon()
            .frame(width: slotSize, height: slotSize)
            .overlay(alignment: .bottom) {
                Circle().fill(.primary).frame(width: R.runningDot, height: R.runningDot)
                    .offset(y: R.runningDot + R.runningDotGap)
                    .opacity(isRunning && model.showsRunningDots ? 1 : 0)
            }
            .overlay(alignment: .topTrailing) {
                if let badge {
                    RingBadgeView(label: badge).offset(x: GlassTokens.Badge.offsetX, y: -GlassTokens.Badge.offsetY)
                }
            }
            .scaleEffect(hovered ? model.popScale : 1)
            .offset(x: outward.x * lift, y: outward.y * lift)
            .animation(R.hoverSpring, value: hovered)
            .onHover { model.hoverChanged($0, id: id) }
            .onTapGesture(perform: action)
            .accessibilityLabel(name)
            .accessibilityValue(badge.map(DockBadge.accessibilityValue) ?? "")
            .accessibilityAddTraits(.isButton)
    }
}
