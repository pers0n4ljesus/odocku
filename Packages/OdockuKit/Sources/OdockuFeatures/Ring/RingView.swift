import OdockuCore
import OdockuDesign
import AppKit
import OdockuSystem
import SwiftUI

/// The ring itself (platter, well, slots, hub). Positioned by `RingOverlayView`.
struct RingView: View {
    @Bindable var model: RingViewModel
    let onOpen: (AppItem) -> Void

    private typealias R = GlassTokens.Ring
    private var center: (x: Double, y: Double) { (R.diameter / 2, R.diameter / 2) }

    var body: some View {
        GlassEffectContainer {
            ZStack {
                Circle()
                    .fill(.clear)
                    .glassEffect(.regular.tint(GlassTokens.Color.tintRegular), in: .circle)
                    .frame(width: R.diameter, height: R.diameter)

                Circle()
                    .fill(GlassTokens.Color.well)
                    .strokeBorder(.white.opacity(0.2), lineWidth: 1)
                    .frame(width: R.wellDiameter, height: R.wellDiameter)

                ForEach(model.placements, id: \.self) { placement in
                    if let item = model.item(for: placement) {
                        switch item {
                        case .app(let app, _):
                            slot(id: app.id, name: app.name, isRunning: app.isRunning,
                                 icon: IconCache.shared.icon(for: app, pointSize: R.slotSize)) { onOpen(app) }
                                .position(point(placement))
                        case .bin:
                            // Bin actions come in a later task; tapping does nothing yet.
                            slot(id: item.id, name: "Bin", isRunning: false,
                                 icon: NSImage(named: NSImage.trashEmptyName) ?? NSImage()) {}
                                .position(point(placement))
                        case .inner:
                            EmptyView() // Inner ring rendering is the next [ui] task.
                        }
                    }
                }

                hub
            }
            .frame(width: R.diameter, height: R.diameter)
        }
    }

    private func point(_ placement: RingPlacement) -> CGPoint {
        let p = RingLayout.point(for: placement, radius: R.slotTrackRadius, center: center)
        return CGPoint(x: p.x, y: p.y)
    }

    private func slot(
        id: String, name: String, isRunning: Bool, icon: NSImage, action: @escaping () -> Void
    ) -> some View {
        let hovered = model.hoveredID == id
        return Image(nsImage: icon)
            .resizable()
            .frame(width: R.slotSize, height: R.slotSize)
            .overlay(alignment: .bottom) {
                Circle().fill(.white).frame(width: R.runningDot, height: R.runningDot)
                    .offset(y: R.runningDot + 5)
                    .opacity(isRunning ? 1 : 0)
            }
            .scaleEffect(hovered ? R.hoverScale : 1)
            .animation(.spring(duration: 0.25), value: hovered)
            .onHover { model.hoveredID = $0 ? id : (model.hoveredID == id ? nil : model.hoveredID) }
            .onTapGesture(perform: action)
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isButton)
    }

    private var hub: some View {
        VStack(spacing: 4) {
            if let title = model.hubTitle {
                Text(title).font(.headline)
                Text("Running").font(.caption).foregroundStyle(.secondary)
            } else {
                Image(systemName: "magnifyingglass").font(.title3)
                Text("Type to search").font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(width: R.hubDiameter, height: R.hubDiameter)
        .glassEffect(.regular.tint(GlassTokens.Color.tintStrong), in: .circle)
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
            RingView(model: model, onOpen: onOpen)
                .position(ringCenter)
        }
        .ignoresSafeArea()
    }
}
