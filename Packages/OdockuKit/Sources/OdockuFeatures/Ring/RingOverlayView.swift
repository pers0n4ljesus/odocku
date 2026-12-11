import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// The ring centred at `ringCenter`, with its window previews and stacks. Laid out in screen coordinates
/// (`screenSize`, y down) and shifted so that only `canvas.rect`, the part the panel covers, is shown.
/// Clicking empty space in the panel closes; clicks outside it close too, as the panel loses key status.
/// Animates in on appear (a swirl growing out of `pointer`); `RingPanelController` animates it out.
/// With Reduce Motion the controller fades the window instead and this view stays still.
struct RingOverlayView: View {
    let model: RingViewModel
    let preview: PreviewController
    let stacks: StackController
    let canvas: RingCanvasModel
    let ringCenter: CGPoint
    /// Where the pointer was; differs from `ringCenter` when the ring is clamped near a screen edge.
    let pointer: CGPoint
    let screenSize: CGSize
    let onOpen: (RingItem) -> Void
    let onOpenStackEntry: (URL) -> Void
    let onOpenStackFolder: () -> Void
    let onDismiss: () -> Void

    private typealias M = GlassTokens.Motion

    var body: some View {
        let shown = model.isPresented
        let scale = shown ? 1 : M.openScale
        let origin = canvas.rect.origin
        ZStack {
            // Catches clicks on empty space; draws nothing (no desktop dim: the panel isn't full-screen).
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)
            // The bands grow by animating their real size and position. Glass is never scaled, rotated or
            // faded: transformed glass renders differently and visibly pops when the animation settles.
            // `.clear` is the fully see-through Liquid Glass variant: no tint, no frosting, like the native Dock.
            Color.clear
                .frame(width: diameter * scale, height: diameter * scale)
                .ringSurface(.clear, in: RingGlassShape(edges: model.geometry.glassEdges))
                .position(
                    x: pointer.x + scale * (ringCenter.x - pointer.x), y: pointer.y + scale * (ringCenter.y - pointer.y)
                )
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
        .frame(width: screenSize.width, height: screenSize.height)
        .offset(x: -origin.x, y: -origin.y)
        .frame(width: canvas.rect.width, height: canvas.rect.height, alignment: .topLeading)
        .ignoresSafeArea()
        .onAppear {
            withAnimation(RingMotion.open) { model.isPresented = true }
        }
    }

    private var diameter: CGFloat { model.geometry.platterDiameter }

    /// The pointer as a unit point inside the ring's frame, so the content grows out of the cursor.
    private var growAnchor: UnitPoint {
        guard diameter > 0 else { return .center }
        return UnitPoint(x: (pointer.x - ringCenter.x) / diameter + 0.5, y: (pointer.y - ringCenter.y) / diameter + 0.5)
    }
}
