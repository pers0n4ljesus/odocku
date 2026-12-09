import AppKit
import OdockuCore

/// The stock "Empty Bin" confirmation alert.
@MainActor
enum EmptyBinAlert {
    /// Shows the alert centred on `screen` and returns true if the user confirmed.
    static func confirm(count: Int?, on screen: NSScreen?) -> Bool {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.icon = NSImage(named: NSImage.trashFullName)
        alert.messageText = BinText.eraseMessage(count: count)
        alert.informativeText = "You can't undo this action."
        let empty = alert.addButton(withTitle: "Empty Bin")
        empty.hasDestructiveAction = true
        let cancel = alert.addButton(withTitle: "Cancel")
        cancel.keyEquivalent = "\u{1b}"
        // Odocku is an accessory app: without activating, the alert would open behind everything.
        let previous = NSWorkspace.shared.frontmostApplication
        NSApp.activate()
        defer { previous?.activate() }  // hand focus back to the user's app
        alert.layout()
        if let screen {
            let size = alert.window.frame.size
            let frame = screen.frame
            alert.window.setFrameOrigin(NSPoint(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2))
        }
        return alert.runModal() == .alertFirstButtonReturn
    }
}
