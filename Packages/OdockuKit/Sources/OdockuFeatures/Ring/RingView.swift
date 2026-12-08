import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// The ring's content (well, dividers, slots, inner items, hub). `RingOverlayView` positions it and draws
/// the glass platter behind it.
struct RingView: View {
    @Bindable var model: RingViewModel
    /// Apps and inner items; the Bin handles its own taps (later task).
    let onOpen: (RingItem) -> Void
    let onDismiss: () -> Void

    @Environment(\.openSettings) private var openSettings
    private typealias R = GlassTokens.Ring
    private var g: RingGeometry { model.geometry }
    private var slotSize: CGFloat { g.slotSize }

    var body: some View {
        // Crisp content on the one glass platter (no glass inside glass).
        ZStack {
            Circle()
                .fill(GlassTokens.Color.well)
                .overlay(Circle().strokeBorder(.white.opacity(R.wellStroke), lineWidth: 1))
                .frame(width: g.wellDiameter, height: g.wellDiameter)
                .opacity(g.hasInnerRing ? 1 : 0)

            let offsets = model.hoverOffsets
            ForEach(Array(model.placements.enumerated()), id: \.element) { index, placement in
                let offset = offsets.indices.contains(index) ? offsets[index] : 0
                Group {
                    switch placement.entry {
                    case .divider:
                        // Rotating the full-platter frame swings the line along the arc about the centre.
                        RingDividerView(placement: placement, geometry: g).rotationEffect(.degrees(offset))
                    case .item:
                        if let item = model.item(for: placement) { outerSlot(item, placement.rotated(by: offset)) }
                    }
                }
                .animation(R.hoverSpring, value: offset)
            }

            ForEach(model.innerPlacements, id: \.self) { placement in
                if case .inner(let inner)? = model.item(for: placement) {
                    innerItem(inner, diameter: g.innerItemDiameter)
                        .position(point(placement, radius: g.innerItemRadius))
                }
            }

            RingHubView(title: model.hubTitle, subtitle: model.hubSubtitle, geometry: g) {
                onDismiss()
                // Menu bar app + non-activating panel: activate first so Settings comes to the front.
                NSApp.activate()
                openSettings()
            }
        }
        .frame(width: g.platterDiameter, height: g.platterDiameter)
        .contentShape(.circle)  // clicks on the platter between slots don't fall through to the scrim
    }

    @ViewBuilder
    private func outerSlot(_ item: RingItem, _ placement: RingPlacement) -> some View {
        let outward = placement.unitVector
        Group {
            switch item {
            case .app(let app, let section):
                // Rasterised at the popped size so magnified icons stay sharp.
                slot(id: app.id, name: app.name, isRunning: app.isRunning, outward: outward) {
                    Image(nsImage: IconCache.shared.icon(for: app, pointSize: slotSize * R.popScale)).resizable()
                } action: {
                    onOpen(item)
                }
                .opacity(section == .recent ? R.recentOpacity : 1)
            case .bin:
                // Bin actions come in a later task; tapping does nothing yet.
                slot(id: item.id, name: "Bin", isRunning: false, outward: outward) {
                    Image(nsImage: NSImage(named: NSImage.trashEmptyName) ?? NSImage()).resizable()
                } action: {}
            case .inner(let inner):
                // Inner ring off: items are regular Dock-style slots, with Finder's icon where there is a file.
                slot(id: inner.id, name: inner.displayName, isRunning: false, outward: outward) {
                    switch inner.target() {
                    case .app(let url), .folder(let url):
                        Image(nsImage: IconCache.shared.icon(forFileAt: url, pointSize: slotSize * R.popScale))
                            .resizable()
                    case .unavailable:
                        RingSymbolChip(item: inner, diameter: slotSize)
                    }
                } action: {
                    onOpen(item)
                }
            }
        }
        .position(point(placement, radius: g.trackRadius))
        .zIndex(model.hoveredID == item.id ? 1 : 0)  // popped icon draws over its neighbours
    }

    private func innerItem(_ inner: InnerItem, diameter: CGFloat) -> some View {
        let id = inner.id
        return RingInnerItemView(
            item: inner, diameter: diameter, isHovered: model.hoveredID == id,
            onHover: { hovering in model.hoveredID = hovering ? id : (model.hoveredID == id ? nil : model.hoveredID) },
            onTap: { onOpen(.inner(inner)) })
    }

    private func point(_ placement: RingPlacement, radius: Double) -> CGPoint {
        let p = RingLayout.point(for: placement, radius: radius, center: g.center)
        return CGPoint(x: p.x, y: p.y)
    }

    private func slot<Icon: View>(
        id: String, name: String, isRunning: Bool, outward: (x: Double, y: Double),
        @ViewBuilder icon: () -> Icon, action: @escaping () -> Void
    ) -> some View {
        let hovered = model.hoveredID == id
        // Dock-style magnification: grow, keeping the inner edge on the track, so the icon pops past the rim.
        let lift = hovered ? slotSize * (R.popScale - 1) / 2 + R.popLift : 0
        return icon()
            .frame(width: slotSize, height: slotSize)
            .overlay(alignment: .bottom) {
                Circle().fill(.white).frame(width: R.runningDot, height: R.runningDot)
                    .offset(y: R.runningDot + R.runningDotGap)
                    .opacity(isRunning ? 1 : 0)
            }
            .scaleEffect(hovered ? R.popScale : 1)
            .offset(x: outward.x * lift, y: outward.y * lift)
            .animation(R.hoverSpring, value: hovered)
            .onHover { model.hoveredID = $0 ? id : (model.hoveredID == id ? nil : model.hoveredID) }
            .onTapGesture(perform: action)
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isButton)
    }
}
