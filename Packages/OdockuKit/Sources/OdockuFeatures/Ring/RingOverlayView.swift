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
    let appearance: RingAppearance
    let ringCenter: CGPoint
    /// Where the pointer was; differs from `ringCenter` when the ring is clamped near a screen edge.
    let pointer: CGPoint
    let screenSize: CGSize
    let onOpen: (RingItem) -> Void
    let stackActions: (String) -> StackActions
    let onDismiss: () -> Void

    private typealias M = GlassTokens.Motion

    var body: some View {
        let shown = model.isPresented
        let scale = shown ? 1 : M.openScale
        let origin = canvas.rect.origin
        ZStack {
            // Catches clicks on empty space; draws nothing (the desktop dim is its own window, `RingDimPanel`).
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)
            // The platter either grows out of the pointer by animating its real size and position, or (Glass
            // animation › Fade) stays full size while the controller fades the window: resizing glass makes Core
            // Animation allocate ~70 MB of GPU memory each time. Glass is never scaled, rotated or faded in SwiftUI.
            // `.clear` is the fully see-through Liquid Glass variant: no tint, no frosting, like the native Dock.
            let platter = appearance.platterFades ? 1 : scale
            Color.clear
                .frame(width: diameter * platter, height: diameter * platter)
                .ringSurface(.clear, in: RingGlassShape(edges: model.geometry.glassEdges), role: .platter)
                .position(
                    x: pointer.x + platter * (ringCenter.x - pointer.x),
                    y: pointer.y + platter * (ringCenter.y - pointer.y))
            // The content (no glass in it) can use cheap transforms, matched to the platter.
            RingView(model: model, openStackIDs: stacks.openItemIDs, onOpen: onOpen, onDismiss: onDismiss)
                .rotationEffect(.degrees(shown ? 0 : M.openSpin))
                .scaleEffect(scale, anchor: growAnchor)
                .position(ringCenter)
            if let target = preview.target {
                PreviewPanelView(controller: preview, target: target).id(target.app.id)
            }
            ForEach(stacks.targets) { target in
                StackPanelView(
                    target: target,
                    thumbnails: stacks.thumbnails,
                    selectedURL: stacks.quickLookTargetID == target.id ? stacks.quickLookEntry?.url : nil,
                    hasClipboardFiles: stacks.hasClipboardFiles,
                    stackIconSize: stacks.stackIconSize,
                    actions: stackActions(target.id)
                )
                .id(target.id)
            }
            if let entry = stacks.quickLookEntry,
                let placement = stacks.quickLookPlacement,
                let target = stacks.quickLookTarget
            {
                let index = target.entries.firstIndex { $0.url == entry.url }
                let actions = stackActions(target.id)
                let side: PreviewPanelLayout.Side =
                    (placement.x + placement.width / 2 < ringCenter.x) ? .leading : .trailing
                StackQuickLookView(
                    entry: entry,
                    index: index,
                    total: target.entries.count,
                    placement: placement,
                    stackCenterX: target.placement.x + target.placement.width / 2,
                    side: side,
                    zoom: stacks.quickLookZoom,
                    onOpen: actions.onOpen,
                    onClose: {
                        stacks.closeQuickLook()
                        model.clearDeferredHover()
                    },
                    onZoomIn: { stacks.adjustQuickLookZoom(by: StackQuickLookLayout.zoomStep) },
                    onZoomOut: { stacks.adjustQuickLookZoom(by: -StackQuickLookLayout.zoomStep) },
                    onResetZoom: { stacks.resetQuickLookZoom() },
                    onZoomChanged: { stacks.setQuickLookZoom($0) },
                    onResize: { stacks.resizeQuickLook(to: $0) }
                )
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
