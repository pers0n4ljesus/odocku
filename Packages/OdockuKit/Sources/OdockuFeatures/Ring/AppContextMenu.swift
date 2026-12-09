import AppKit
import OdockuCore

/// Builds the stock NSMenu for an app slot from `AppMenuModel` entries. Items call back through `perform`.
@MainActor
final class AppContextMenu: NSObject {
    enum Action {
        case focus(WindowInfo)
        case keepInOdocku
        case showInFinder, open, hide, quit, forceQuit
    }

    private let perform: (Action) -> Void
    private var actions: [ObjectIdentifier: Action] = [:]

    init(perform: @escaping (Action) -> Void) { self.perform = perform }

    func menu(for entries: [AppMenuEntry], appName: String) -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        for entry in entries {
            switch entry {
            case .separator: menu.addItem(.separator())
            case .window(let window, let checked):
                let title = window.title.isEmpty ? appName : window.title
                add(to: menu, title: title, action: .focus(window), checked: checked)
            case .keepInOdocku(let checked):
                add(to: menu, title: "Keep in Odocku", action: .keepInOdocku, checked: checked)
            case .showInFinder(let enabled):
                add(to: menu, title: "Show in Finder", action: .showInFinder, enabled: enabled)
            case .open: add(to: menu, title: "Open", action: .open)
            case .hide: add(to: menu, title: "Hide", action: .hide, key: "h")
            case .quit:
                add(to: menu, title: "Quit", action: .quit, key: "q")
                let force = add(
                    to: menu, title: "Force Quit", action: .forceQuit, key: "q", modifiers: [.command, .option])
                force.isAlternate = true
            }
        }
        return menu
    }

    @discardableResult
    private func add(
        to menu: NSMenu, title: String, action: Action, checked: Bool = false, enabled: Bool = true,
        key: String = "", modifiers: NSEvent.ModifierFlags = [.command]
    ) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: #selector(fire(_:)), keyEquivalent: key)
        item.target = self
        item.isEnabled = enabled
        item.state = checked ? .on : .off
        if !key.isEmpty { item.keyEquivalentModifierMask = modifiers }
        actions[ObjectIdentifier(item)] = action
        menu.addItem(item)
        return item
    }

    @objc private func fire(_ sender: NSMenuItem) {
        guard let action = actions[ObjectIdentifier(sender)] else { return }
        perform(action)
    }
}
