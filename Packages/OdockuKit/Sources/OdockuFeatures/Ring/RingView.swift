import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// The ring itself (platter, well, dividers, slots, inner items, hub). Positioned by `RingOverlayView`.
struct RingView: View {
    @Bindable var model: RingViewModel
    let onOpen: (AppItem) -> Void
    let onDismiss: () -> Void

    @Environment(\.openSettings) private var openSettings
    private typealias R = GlassTokens.Ring
    private var g: RingGeometry { model.geometry }
    private var slotSize: CGFloat { g.slotSize }

    var body: some View {
        // One native glass platter; everything else is its crisp content (no glass inside glass).
        ZStack {
            Circle()
                .fill(GlassTokens.Color.well)
                .overlay(Circle().strokeBorder(.white.opacity(R.wellStroke), lineWidth: 1))
                .frame(width: g.wellDiameter, height: g.wellDiameter)
                .opacity(g.hasInnerRing ? 1 : 0)

            ForEach(model.placements, id: \.self) { placement in
                switch placement.entry {
                case .divider: RingDividerView(placement: placement, geometry: g)
                case .item: if let item = model.item(for: placement) { outerSlot(item, placement) }
                }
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
        // `.clear` = the see-through Liquid Glass variant (less frosting than `.regular`), like the native Dock.
        .glassEffect(.clear, in: .circle)
    }

    @ViewBuilder
    private func outerSlot(_ item: RingItem, _ placement: RingPlacement) -> some View {
        let outward = placement.unitVector
        Group {
            switch item {
            case .app(let app, let section):
                slot(
                    id: app.id, name: app.name, isRunning: app.isRunning, outward: outward,
                    // Rasterised at the popped size so magnified icons stay sharp.
                    icon: IconCache.shared.icon(for: app, pointSize: slotSize * R.popScale)
                ) { onOpen(app) }
                .opacity(section == .recent ? R.recentOpacity : 1)
            case .bin:
                // Bin actions come in a later task; tapping does nothing yet.
                slot(
                    id: item.id, name: "Bin", isRunning: false, outward: outward,
                    icon: NSImage(named: NSImage.trashEmptyName) ?? NSImage()
                ) {}
            case .inner(let inner):
                innerItem(inner, diameter: slotSize)  // Inner ring off: items sit on the outer track.
            }
        }
        .position(point(placement, radius: g.trackRadius))
        .zIndex(model.hoveredID == item.id ? 1 : 0)  // popped icon draws over its neighbours
    }

    private func innerItem(_ inner: InnerItem, diameter: CGFloat) -> some View {
        let id = inner.id
        return RingInnerItemView(item: inner, diameter: diameter, isHovered: model.hoveredID == id) { hovering in
            model.hoveredID = hovering ? id : (model.hoveredID == id ? nil : model.hoveredID)
        }
    }

    private func point(_ placement: RingPlacement, radius: Double) -> CGPoint {
        let p = RingLayout.point(for: placement, radius: radius, center: g.center)
        return CGPoint(x: p.x, y: p.y)
    }

    private func slot(
        id: String, name: String, isRunning: Bool, outward: (x: Double, y: Double), icon: NSImage,
        action: @escaping () -> Void
    ) -> some View {
        let hovered = model.hoveredID == id
        // Dock-style magnification: grow, keeping the inner edge on the track, so the icon pops past the rim.
        let lift = hovered ? slotSize * (R.popScale - 1) / 2 + R.popLift : 0
        return Image(nsImage: icon)
            .resizable()
            .frame(width: slotSize, height: slotSize)
            .overlay(alignment: .bottom) {
                Circle().fill(.white).frame(width: R.runningDot, height: R.runningDot)
                    .offset(y: R.runningDot + R.runningDotGap)
                    .opacity(isRunning ? 1 : 0)
            }
            .scaleEffect(hovered ? R.popScale : 1)
            .offset(x: outward.x * lift, y: outward.y * lift)
            .animation(.spring(duration: 0.25, bounce: 0.2), value: hovered)
            .onHover { model.hoveredID = $0 ? id : (model.hoveredID == id ? nil : model.hoveredID) }
            .onTapGesture(perform: action)
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isButton)
    }
}

/// Full-screen overlay: dim scrim + ring centred at `ringCenter`. Clicking the scrim closes.
struct RingOverlayView: View {
    let model: RingViewModel
    let ringCenter: CGPoint
    let onOpen: (AppItem) -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.18)
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)
            RingView(model: model, onOpen: onOpen, onDismiss: onDismiss)
                .position(ringCenter)
        }
        .ignoresSafeArea()
    }
}
