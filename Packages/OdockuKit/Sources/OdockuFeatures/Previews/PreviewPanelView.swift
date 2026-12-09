import OdockuCore
import OdockuDesign
import SwiftUI

/// The fanned-out window previews beside the ring. Positioned in overlay coordinates from `target.placement`.
/// The glass grows out of the tail tip by animating its real frame (never scaled or faded);
/// the content on top fades and scales in.
struct PreviewPanelView: View {
    let controller: PreviewController
    let target: PreviewController.Target

    @State private var shown = false
    private typealias P = GlassTokens.Preview

    var body: some View {
        let p = target.placement
        let s = shown ? 1 : P.openScale
        let tip = CGPoint(x: p.nearEdgeX, y: p.y + p.tailY)
        let centre = CGPoint(x: p.x + p.width / 2, y: p.y + p.height / 2)
        ZStack {
            Color.clear
                .frame(width: p.width * s, height: p.height * s)
                .glassEffect(.clear, in: PreviewPanelShape(side: p.side, tailY: p.tailY * s))
                .position(x: tip.x + s * (centre.x - tip.x), y: tip.y + s * (centre.y - tip.y))
            content(p)
                .frame(width: p.width, height: p.height, alignment: .topLeading)
                .contentShape(Rectangle())
                .onTapGesture {}  // clicking the panel background must not dismiss the ring
                .onHover { controller.panelHoverChanged($0) }
                .opacity(shown ? 1 : 0)
                .scaleEffect(shown ? 1 : P.openScale, anchor: UnitPoint(x: p.side == .trailing ? 0 : 1, y: p.tailY / max(1, p.height)))
                .position(centre)
        }
        .onAppear { withAnimation(.easeOut(duration: P.openDuration)) { shown = true } }
    }

    private func content(_ p: PreviewPanelLayout.Placement) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .frame(height: P.headerHeight)
            tiles
                .padding(.top, P.headerSpacing)
            if target.showsFooter {
                footer
                    .frame(height: P.footerHeight)
                    .padding(.top, P.footerSpacing)
            }
        }
        .padding(P.panelPadding)
        .padding(p.side == .trailing ? .leading : .trailing, P.tailLength)
    }

    private var footer: some View {
        HStack(spacing: P.headerSubtitleSpacing) {
            if target.needsScreenRecording {
                Text("Turn on Screen Recording to see live window previews")
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                Button("Turn On…") { controller.requestScreenRecording() }
                    .controlSize(.small)
            } else {
                Text("Faded = minimised · on another Space")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
    }

    private var header: some View {
        HStack(spacing: P.headerSubtitleSpacing) {
            Text(target.app.name).font(.callout.weight(.semibold)).foregroundStyle(.primary).lineLimit(1)
            Text(target.windows.count == 1 ? "1 window" : "\(target.windows.count) windows")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var tiles: some View {
        let grid = target.grid
        let columns = HStack(alignment: .top, spacing: P.tileSpacing) {
            ForEach(0..<grid.columns, id: \.self) { column in
                VStack(spacing: P.tileSpacing) {
                    ForEach(grid.indices(inColumn: column), id: \.self) { index in
                        let window = target.windows[index]
                        PreviewTileView(
                            window: window, app: target.app, image: controller.thumbnails[window.id],
                            onTap: { controller.activate(window) })
                    }
                }
            }
        }
        if grid.scrolls {
            ScrollView(.horizontal) { columns }
                .frame(width: grid.visibleWidth, height: PreviewMetrics.gridHeight(grid))
        } else {
            columns.frame(width: grid.visibleWidth, height: PreviewMetrics.gridHeight(grid), alignment: .topLeading)
        }
    }
}
