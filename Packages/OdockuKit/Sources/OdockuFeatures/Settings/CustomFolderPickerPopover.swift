import OdockuCore
import OdockuDesign
import SwiftUI

/// Popover for customizing a pinned folder's display name, tint colour, and SF Symbol.
struct CustomFolderPickerPopover: View {
    let folder: CustomFolder
    let onChange: (CustomFolder) -> Void

    private typealias S = GlassTokens.SettingsList

    private var nameBinding: Binding<String> {
        Binding(
            get: { folder.name },
            set: { newValue in
                var updated = folder
                updated.name = newValue
                onChange(updated)
            })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: S.popoverSpacing) {
            HStack(spacing: S.popoverSpacing) {
                RingSymbolChip(item: .custom(folder), diameter: S.symbolCellSize, onGlass: false)
                TextField("Display name", text: nameBinding, prompt: Text(folder.url.lastPathComponent))
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: S.tintSwatchSpacing) {
                Text("Color").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: S.tintSwatchSpacing) {
                    ForEach(FolderTint.allCases, id: \.self) { tint in
                        swatch(for: tint)
                    }
                }
            }

            VStack(alignment: .leading, spacing: S.tintSwatchSpacing) {
                Text("Icon").font(.caption).foregroundStyle(.secondary)
                LazyVGrid(
                    columns: Array(
                        repeating: GridItem(.flexible(), spacing: S.tintSwatchSpacing), count: S.symbolColumns),
                    spacing: S.tintSwatchSpacing
                ) {
                    ForEach(CustomFolder.curatedSymbols, id: \.self) { symbol in
                        symbolCell(symbol)
                    }
                }
            }
        }
        .padding(S.popoverPadding)
        .frame(width: S.popoverWidth)
    }

    private func swatch(for tint: FolderTint) -> some View {
        let selected = folder.tint == tint
        return Button {
            var updated = folder
            updated.tint = tint
            onChange(updated)
        } label: {
            ZStack {
                if let color = tint.swiftUIColor {
                    Circle().fill(color)
                } else {
                    Circle()
                        .fill(Color.primary.opacity(S.neutralSwatchOpacity))
                        .overlay(
                            Circle().strokeBorder(Color.primary.opacity(S.neutralSwatchStrokeOpacity), lineWidth: 1)
                        )
                        .overlay(
                            Image(systemName: "circle.slash")
                                .font(.system(size: S.tintSwatchSize * S.tintNoneGlyphRatio, weight: .medium))
                                .foregroundStyle(.secondary))
                }
            }
            .frame(width: S.tintSwatchSize, height: S.tintSwatchSize)
            .padding(S.tintSelectedInset)
            .overlay(
                Circle().strokeBorder(selected ? Color.accentColor : .clear, lineWidth: S.tintRingWidth))
        }
        .buttonStyle(.plain)
        .help(tint.displayName)
        .accessibilityLabel(tint.displayName)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func symbolCell(_ symbol: String) -> some View {
        let selected = folder.symbolName == symbol
        return Button {
            var updated = folder
            updated.symbolName = symbol
            onChange(updated)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: S.symbolGlyphSize, weight: .semibold))
                .foregroundStyle(selected ? Color.accentColor : Color.primary)
                .frame(width: S.symbolCellSize, height: S.symbolCellSize)
                .background(
                    RoundedRectangle(cornerRadius: S.symbolCornerRadius, style: .continuous)
                        .fill(selected ? Color.accentColor.opacity(S.selectedCellFillOpacity) : .clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: S.symbolCornerRadius, style: .continuous)
                        .strokeBorder(
                            selected ? Color.accentColor.opacity(S.selectedCellStrokeOpacity) : .clear, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(symbol)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
