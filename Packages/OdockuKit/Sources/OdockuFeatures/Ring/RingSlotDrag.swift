import OdockuDesign
import SwiftUI

/// Drag gesture for an app slot, reported in the ring's coordinate space.
struct RingSlotDrag: ViewModifier {
    static let space = "ring"
    let model: RingViewModel
    let id: String
    /// Resets to false when the gesture ends or is cancelled by the system (no `onEnded` then).
    @GestureState private var active = false

    func body(content: Content) -> some View {
        content
            .gesture(
                DragGesture(minimumDistance: GlassTokens.Ring.dragMinDistance, coordinateSpace: .named(Self.space))
                    .updating($active) { _, state, _ in state = true }
                    .onChanged { model.dragChanged(id: id, location: $0.location) }
                    .onEnded { model.dragEnded(location: $0.location) })
            .onChange(of: active) { _, isActive in
                if !isActive { model.cancelDrag() }  // after `onEnded`, which already cleared it
            }
    }
}
