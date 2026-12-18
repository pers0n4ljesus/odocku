import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem

/// The list view of a stack: a stock menu with small icons, folders as lazily filled submenus and a final
/// "Open in Finder". Retained by the panel controller while it is up.
@MainActor
final class StackListMenu: NSObject, NSMenuDelegate {
    private let onOpen: (URL) -> Void
    private var onOpenPrivacySettings: (() -> Void)?
    private var folders: [ObjectIdentifier: URL] = [:]
    private typealias S = GlassTokens.Stack

    init(onOpen: @escaping (URL) -> Void) { self.onOpen = onOpen }

    func menu(
        folder: URL, entries: [StackEntry], permissionDenied: Bool = false,
        onOpenPrivacySettings: (() -> Void)? = nil
    ) -> NSMenu {
        self.onOpenPrivacySettings = onOpenPrivacySettings
        let menu = NSMenu()
        menu.autoenablesItems = false
        if permissionDenied {
            let notice = NSMenuItem(title: "Folder access denied", action: nil, keyEquivalent: "")
            notice.isEnabled = false
            menu.addItem(notice)
            let settings = NSMenuItem(
                title: "Open Privacy & Security…", action: #selector(openPrivacySettings(_:)), keyEquivalent: "")
            settings.target = self
            menu.addItem(settings)
            menu.addItem(.separator())
            menu.addItem(openItem(title: "Open in Finder", url: folder, icon: false))
            return menu
        }
        for entry in entries { menu.addItem(item(for: entry)) }
        if !entries.isEmpty { menu.addItem(.separator()) }
        menu.addItem(openItem(title: "Open in Finder", url: folder, icon: false))
        return menu
    }

    private func item(for entry: StackEntry) -> NSMenuItem {
        let item = openItem(title: entry.name, url: entry.url, icon: true)
        if entry.isDirectory {
            let submenu = NSMenu(title: entry.name)
            submenu.delegate = self
            submenu.autoenablesItems = false
            folders[ObjectIdentifier(submenu)] = entry.url
            item.submenu = submenu
            item.action = nil
        }
        return item
    }

    private func openItem(title: String, url: URL, icon: Bool) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: #selector(choose(_:)), keyEquivalent: "")
        item.target = self
        item.representedObject = url
        if icon { item.image = IconCache.shared.icon(forFileAt: url, pointSize: S.menuIconSize) }
        return item
    }

    @objc private func choose(_ sender: NSMenuItem) {
        if let url = sender.representedObject as? URL { onOpen(url) }
    }

    @objc private func openPrivacySettings(_ sender: NSMenuItem) {
        onOpenPrivacySettings?()
    }

    /// Fills a folder's submenu the first time it opens.
    func menuNeedsUpdate(_ menu: NSMenu) {
        guard menu.items.isEmpty, let url = folders[ObjectIdentifier(menu)] else { return }
        let entries = StackSort.name.sorted((try? LiveFolderContentsReader.read(url)) ?? [])
        menu.addItem(openItem(title: "Open Folder", url: url, icon: false))
        if !entries.isEmpty { menu.addItem(.separator()) }
        for entry in entries { menu.addItem(item(for: entry)) }
    }
}
