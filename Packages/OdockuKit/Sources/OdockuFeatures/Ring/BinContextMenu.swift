import AppKit

/// The Bin's stock NSMenu, Dock-style: Open Bin, Empty Bin…. Items call back through `perform`.
@MainActor
final class BinContextMenu: NSObject {
    enum Action { case open, empty }

    private let perform: (Action) -> Void
    private var actions: [ObjectIdentifier: Action] = [:]

    init(perform: @escaping (Action) -> Void) { self.perform = perform }

    /// `canEmpty` is false only when the Bin is known to be empty.
    func menu(canEmpty: Bool) -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        add(to: menu, title: "Open Bin", action: .open, key: "o", modifiers: [.command])
        add(to: menu, title: "Empty Bin…", action: .empty, enabled: canEmpty, key: "\u{8}", modifiers: [.command, .shift])
        return menu
    }

    private func add(
        to menu: NSMenu, title: String, action: Action, enabled: Bool = true, key: String,
        modifiers: NSEvent.ModifierFlags
    ) {
        let item = NSMenuItem(title: title, action: #selector(fire(_:)), keyEquivalent: key)
        item.target = self
        item.isEnabled = enabled
        item.keyEquivalentModifierMask = modifiers
        actions[ObjectIdentifier(item)] = action
        menu.addItem(item)
    }

    @objc private func fire(_ sender: NSMenuItem) {
        guard let action = actions[ObjectIdentifier(sender)] else { return }
        perform(action)
    }
}
