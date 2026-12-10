import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// Full-screen overlay: dim scrim + ring centred at `ringCenter`. Clicking the scrim closes.
/// Animates in on appear (a swirl growing out of `pointer`); `RingPanelController` animates it out.
/// With Reduce Motion the controller fades the window instead and this view stays still.
struct RingOverlayView: View {
    let model: RingViewModel
    let preview: PreviewController
    let stacks: StackController
    let ringCenter: CGPoint
    /// Where the pointer was; differs from `ringCenter` when the ring is clamped near a screen edge.
    let pointer: CGPoint
    /// Height of the screen the overlay covers, to keep the hint pill clear of a ring opened near the bottom.
    let screenHeight: CGFloat
    let onOpen: (RingItem) -> Void
    let onOpenStackEntry: (URL) -> Void
    let onOpenStackFolder: () -> Void
    let onDismiss: () -> Void

    private typealias M = GlassTokens.Motion
    private typealias H = GlassTokens.Hint

    var body: some View {
        let shown = model.isPresented
        let scale = shown ? 1 : M.openScale
        ZStack {
            GlassTokens.Color.scrim
                .opacity(shown ? 1 : 0)
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)
            // Slides up from below the screen edge by animating its real position (glass is never transformed).
            if showsHint {
                RingHintPill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, shown ? H.bottomMargin : -(H.height + H.bottomMargin))
            }
            // The bands grow by animating their real size and position. Glass is never scaled, rotated or
            // faded: transformed glass renders differently and visibly pops when the animation settles.
            // `.clear` is the fully see-through Liquid Glass variant: no tint, no frosting, like the native Dock.
            Color.clear
                .frame(width: diameter * scale, height: diameter * scale)
                .ringSurface(.clear, in: RingGlassShape(edges: model.geometry.glassEdges))
                .position(x: pointer.x + scale * (ringCenter.x - pointer.x), y: pointer.y + scale * (ringCenter.y - pointer.y))
            // The content (no glass in it) can use cheap transforms, matched to the platter.
            RingView(model: model, onOpen: onOpen, onDismiss: onDismiss)
                .rotationEffect(.degrees(shown ? 0 : M.openSpin))
                .scaleEffect(scale, anchor: growAnchor)
                .position(ringCenter)
            if let target = preview.target {
                PreviewPanelView(controller: preview, target: target).id(target.app.id)
            }
            if let target = stacks.target {
                StackPanelView(target: target, onOpen: onOpenStackEntry, onOpenFolder: onOpenStackFolder)
                    .id(target.item.id)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(RingMotion.open) { model.isPresented = true }
        }
    }

    private var diameter: CGFloat { model.geometry.platterDiameter }

    /// Hidden when the ring would overlap it (opened near the bottom edge): glass never stacks on glass.
    private var showsHint: Bool {
        ringCenter.y + diameter / 2 + H.ringClearance <= screenHeight - H.bottomMargin - H.height
    }

    /// The pointer as a unit point inside the ring's frame, so the content grows out of the cursor.
    private var growAnchor: UnitPoint {
        guard diameter > 0 else { return .center }
        return UnitPoint(x: (pointer.x - ringCenter.x) / diameter + 0.5, y: (pointer.y - ringCenter.y) / diameter + 0.5)
    }
}
