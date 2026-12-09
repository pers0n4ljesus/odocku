import OdockuDesign
import OdockuSystem
import SwiftUI

/// The icon following the pointer during a drag, at the popped size; faded once it leaves the platter.
struct RingDraggedIcon: View {
    let drag: RingDragState
    let slotSize: CGFloat
    private typealias R = GlassTokens.Ring

    var body: some View {
        Image(nsImage: IconCache.shared.icon(for: drag.app, pointSize: slotSize * R.popScale)).resizable()
            .frame(width: slotSize, height: slotSize)
            .scaleEffect(R.popScale)
            .opacity(drag.isOutside ? R.dragOutsideOpacity : 1)
            .animation(R.dragFade, value: drag.isOutside)
            .position(drag.location)
            .allowsHitTesting(false)
    }
}
