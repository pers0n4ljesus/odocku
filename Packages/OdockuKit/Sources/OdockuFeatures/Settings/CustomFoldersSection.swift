import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Settings › Ring › "Custom folders": up to 5 user-pinned folders with custom SF Symbols and tint colours.
struct CustomFoldersSection: View {
    // UserDefaults stays the only source of truth: edits write it first,
    // and this copy re-reads it on external changes (import/reset).
    @State private var folders: [CustomFolder] = CustomFolderStore.load()
    @State private var editingID: UUID?

    private typealias S = GlassTokens.SettingsList

    var body: some View {
        Section {
            ForEach(Array(folders.enumerated()), id: \.element.id) { index, folder in
                row(for: folder, at: index)
            }
            Button("Add Folder…", action: addFolder)
                .disabled(folders.count >= CustomFolder.maxCount)
        } header: {
            Text("Custom folders")
        } footer: {
            Text("Pin up to 5 folders to the inner ring with custom icons.")
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            let loaded = CustomFolderStore.load()
            if loaded != folders { folders = loaded }
        }
    }

    private func row(for folder: CustomFolder, at index: Int) -> some View {
        let isEditing = Binding(
            get: { editingID == folder.id },
            set: { editingID = $0 ? folder.id : (editingID == folder.id ? nil : editingID) })
        return HStack {
            Button {
                editingID = folder.id
            } label: {
                RingSymbolChip(item: .custom(folder), diameter: S.folderChipSize, onGlass: false)
            }
            .buttonStyle(.plain)
            .help("Customize icon and color")
            .accessibilityLabel("Customize \(folder.displayName)")
            .popover(isPresented: isEditing, arrowEdge: .trailing) {
                CustomFolderPickerPopover(folder: folder) { updated in
                    save(CustomFolderStore.updating(updated, in: folders))
                }
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(folder.displayName)
                    .lineLimit(1)
                Text(folder.abbreviatedPath())
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            Button {
                editingID = folder.id
            } label: {
                Image(systemName: "paintbrush")
            }
            .buttonStyle(.borderless)
            .help("Customize icon and color")
            .accessibilityLabel("Customize \(folder.displayName)")

            if folders.count > 1 {
                Button {
                    save(CustomFolderStore.moving(id: folder.id, direction: -1, in: folders))
                } label: {
                    Image(systemName: "chevron.up")
                }
                .buttonStyle(.borderless)
                .disabled(index == 0)
                .help("Move up")
                .accessibilityLabel("Move \(folder.displayName) up")

                Button {
                    save(CustomFolderStore.moving(id: folder.id, direction: 1, in: folders))
                } label: {
                    Image(systemName: "chevron.down")
                }
                .buttonStyle(.borderless)
                .disabled(index == folders.count - 1)
                .help("Move down")
                .accessibilityLabel("Move \(folder.displayName) down")
            }

            Button {
                if editingID == folder.id { editingID = nil }
                save(CustomFolderStore.removing(id: folder.id, from: folders))
            } label: {
                Image(systemName: "minus.circle")
            }
            .buttonStyle(.borderless)
            .help("Remove")
            .accessibilityLabel("Remove \(folder.displayName)")
        }
    }

    private func save(_ updated: [CustomFolder]) {
        let clean = CustomFolderStore.sanitized(updated)
        CustomFolderStore.save(clean)
        folders = clean
    }

    private func addFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let updated = CustomFolderStore.adding(CustomFolder(url: url), to: CustomFolderStore.load())
        save(updated)
    }
}
