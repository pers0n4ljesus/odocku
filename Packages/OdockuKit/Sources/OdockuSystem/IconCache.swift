import AppKit
import OdockuCore

/// App icons rasterised once at the size they are drawn (keeps memory flat; see ARCHITECTURE.md budget).
@MainActor
public final class IconCache {
    public static let shared = IconCache()
    private let cache = NSCache<NSString, NSImage>()

    private init() { cache.countLimit = 128 }

    public func icon(for item: AppItem, pointSize: CGFloat, scale: CGFloat = 2) -> NSImage {
        rasterised(key: item.id, pointSize: pointSize, scale: scale) {
            item.url.map { NSWorkspace.shared.icon(forFile: $0.path) } ?? NSWorkspace.shared.icon(for: .application)
        }
    }

    /// Finder's icon for a file or folder (e.g. the Downloads folder's own icon, as the Dock shows it).
    public func icon(forFileAt url: URL, pointSize: CGFloat, scale: CGFloat = 2) -> NSImage {
        rasterised(key: url.path, pointSize: pointSize, scale: scale) { NSWorkspace.shared.icon(forFile: url.path) }
    }

    private func rasterised(
        key id: String, pointSize: CGFloat, scale: CGFloat, source makeSource: () -> NSImage
    ) -> NSImage {
        let key = "\(id)@\(Int(pointSize * scale))" as NSString
        if let hit = cache.object(forKey: key) { return hit }

        let source = makeSource()
        var rect = CGRect(x: 0, y: 0, width: pointSize * scale, height: pointSize * scale)
        let image: NSImage
        if let cg = source.cgImage(forProposedRect: &rect, context: nil, hints: nil) {
            image = NSImage(cgImage: cg, size: NSSize(width: pointSize, height: pointSize))
        } else {
            image = source
        }
        cache.setObject(image, forKey: key)
        return image
    }
}
