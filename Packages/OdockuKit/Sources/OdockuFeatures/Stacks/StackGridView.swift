import CoreGraphics
import OdockuCore
import OdockuDesign
import SwiftUI

/// The grid: one glass panel beside the ring with a scrollable grid of icons and names, and an Open in
/// Finder button in its top corner. The panel slides in by its real position; only the content fades.
struct StackGridView: View {
    let target: StackController.Target
    let thumbnails: [URL: CGImage]
    let selectedURL: URL?
    let onHoverEntry: (URL?) -> Void
    let onOpen: (URL) -> Void
    let onOpenFolder: () -> Void

    @State private var shown = RingMotion.reduceMotion
    @State private var hovered: URL?
    private typealias S = GlassTokens.Stack

    var body: some View {
        let p = target.placement
        let grid = StackGridLayout(
            count: target.entries.count, maxColumns: S.gridMaxColumns, maxVisibleRows: S.gridMaxVisibleRows)
        let slide = (p.side == .trailing ? -1 : 1) * S.slideDistance
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(action: onOpenFolder) {
                    Image(systemName: "folder").frame(width: S.gridHeaderHeight, height: S.gridHeaderHeight)
                }
                .buttonStyle(.plain)
                .help("Open in Finder")
                .accessibilityLabel("Open in Finder")
            }
            .frame(height: S.gridHeaderHeight)
            if grid.rows > 0 {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVGrid(
                            columns: Array(
                                repeating: GridItem(.fixed(S.gridCellWidth), spacing: 0), count: grid.columns),
                            spacing: 0
                        ) {
                            ForEach(target.entries) { entry in
                                cell(entry).id(entry.url)
                            }
                        }
                    }
                    .scrollIndicators(.never)
                    .frame(height: CGFloat(grid.visibleRows) * S.gridCellHeight)
                    .onChange(of: selectedURL) { _, url in
                        guard let url else { return }
                        withAnimation(S.spring) { proxy.scrollTo(url) }
                    }
                }
            }
        }
        .padding(S.gridPadding)
        .frame(width: p.width, height: p.height)
        .ringSurface(.regular, in: RoundedRectangle(cornerRadius: S.gridCorner, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture {}  // taps on the panel's gaps don't dismiss
        .position(x: p.x + p.width / 2 + (shown ? 0 : slide), y: p.y + p.height / 2)
        .animation(S.spring, value: shown)
        .onAppear { shown = true }
    }

    private func cell(_ entry: StackEntry) -> some View {
        let isSelected = selectedURL == entry.url
        return VStack(spacing: 4) {
            StackEntryIconView(url: entry.url, thumbnail: thumbnails[entry.url])
                .scaleEffect(hovered == entry.url ? S.hoverScale : 1)
                .animation(S.spring, value: hovered)
            Text(entry.name).font(.caption).lineLimit(2).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
        .frame(width: S.gridCellWidth, height: S.gridCellHeight, alignment: .top)
        .background {
            if isSelected {
                RoundedRectangle(cornerRadius: S.selectionCorner, style: .continuous)
                    .fill(Color.accentColor.opacity(S.selectionFillOpacity))
                    .overlay {
                        RoundedRectangle(cornerRadius: S.selectionCorner, style: .continuous)
                            .strokeBorder(Color.accentColor, lineWidth: S.selectionStrokeWidth)
                    }
            }
        }
        .contentShape(Rectangle())
        .onHover { inside in
            let next = inside ? entry.url : (hovered == entry.url ? nil : hovered)
            hovered = next
            onHoverEntry(next)
        }
        .onTapGesture { onOpen(entry.url) }
        .accessibilityLabel(entry.name)
        .accessibilityAddTraits(.isButton)
    }
}
