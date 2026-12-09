import OdockuCore
import OdockuDesign
import SwiftUI

/// Rounded rectangle with a small triangular tail on the edge facing the ring. The glass shape of the panel.
/// The rect includes the tail's length on the near side.
struct PreviewPanelShape: Shape {
    let side: PreviewPanelLayout.Side
    /// Tail tip y within the rect.
    var tailY: CGFloat

    var animatableData: CGFloat {
        get { tailY }
        set { tailY = newValue }
    }

    private typealias P = GlassTokens.Preview

    func path(in rect: CGRect) -> Path {
        // Built with the tail on the left edge, then mirrored for a panel left of the ring.
        let body = CGRect(x: rect.minX + P.tailLength, y: rect.minY, width: max(0, rect.width - P.tailLength), height: rect.height)
        let radius = min(P.panelCorner, body.height / 2, body.width / 2)
        let half = P.tailWidth / 2
        let lo = rect.minY + radius + half
        let y = lo <= rect.maxY - radius - half ? min(max(tailY, lo), rect.maxY - radius - half) : rect.midY
        var tail = Path()
        tail.move(to: CGPoint(x: body.minX + 1, y: y - half))
        tail.addLine(to: CGPoint(x: rect.minX, y: y))
        tail.addLine(to: CGPoint(x: body.minX + 1, y: y + half))
        tail.closeSubpath()
        let path = Path(roundedRect: body, cornerRadius: radius, style: .continuous).union(tail)
        guard side == .leading else { return path }
        return path.applying(CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: rect.minX + rect.maxX, ty: 0))
    }
}
