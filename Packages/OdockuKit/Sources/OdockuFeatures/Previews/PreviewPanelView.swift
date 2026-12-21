import OdockuCore
import OdockuDesign
import SwiftUI

/// Bare window thumbnails beside the ring, with one dot per window underneath (the hovered one lit) when
/// there are two or more.
/// No platter, header or titles (user decision 2026-12-09): the previews explain themselves.
/// Positioned in overlay coordinates from `target.placement`; grows out of the edge facing the ring.
struct PreviewPanelView: View {
    let controller: PreviewController
    let target: PreviewController.Target

    @State private var shown = false
    private typealias P = GlassTokens.Preview

    var body: some View {
        let p = target.placement
        VStack(spacing: P.dotsTopSpacing) {
            tiles
            if PreviewMetrics.showsDots(windowCount: target.windows.count) { dots }
        }
        .frame(width: p.width, height: p.height)
        .contentShape(Rectangle())  // gaps between thumbnails keep the previews open and don't dismiss the ring
        .onTapGesture {}
        .onHover { controller.panelHoverChanged($0) }
        .opacity(shown ? 1 : 0)
        .scaleEffect(shown ? 1 : P.openScale, anchor: p.side == .trailing ? .leading : .trailing)
        .position(x: p.x + p.width / 2, y: p.y + p.height / 2)
        .onAppear { withAnimation(.easeOut(duration: P.openDuration)) { shown = true } }
    }

    @ViewBuilder
    private var tiles: some View {
        let grid = target.grid
        let columns = HStack(alignment: .center, spacing: P.tileSpacing) {
            ForEach(0..<grid.columns, id: \.self) { column in
                let colWidth = CGFloat(grid.width(ofColumn: column))
                VStack(spacing: P.tileSpacing) {
                    ForEach(grid.indices(inColumn: column), id: \.self) { index in
                        let window = target.windows[index]
                        PreviewTileView(
                            window: window, app: target.app, image: controller.thumbnails[window.id],
                            isHovered: controller.selectedWindow == window.id,
                            onHover: { controller.tileHoverChanged($0, id: window.id) },
                            onTap: { controller.activate(window) },
                            tile: target.tile,
                            columnWidth: colWidth,
                            onClose: controller.closeEnabled ? { controller.close(window) } : nil
                        )
                        .id(window.id)
                    }
                }
                .frame(width: colWidth)
            }
        }
        if grid.scrolls {
            ScrollViewReader { reader in
                ScrollView(.horizontal) { columns }
                    .scrollIndicators(.never)
                    .onChange(of: controller.selectedWindow) { _, id in  // keep the keyboard selection in view
                        guard let id else { return }
                        withAnimation(.easeOut(duration: P.openDuration)) { reader.scrollTo(id) }
                    }
            }
            .frame(width: grid.visibleWidth, height: PreviewMetrics.gridHeight(grid, tile: target.tile))
        } else {
            columns.frame(width: grid.visibleWidth, height: PreviewMetrics.gridHeight(grid, tile: target.tile))
        }
    }

    private var dots: some View {
        HStack(spacing: P.dotSpacing) {
            ForEach(target.windows) { window in
                Circle()
                    .fill(.primary)
                    .frame(width: P.dotSize, height: P.dotSize)
                    .opacity(controller.selectedWindow == window.id ? 1 : P.dotDimOpacity)
            }
        }
        .animation(.easeOut(duration: P.openDuration), value: controller.selectedWindow)
        .accessibilityHidden(true)
    }
}
