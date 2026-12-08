import AppKit
import OdockuCore

/// App icons rasterised once at the size they are drawn (keeps memory flat; see ARCHITECTURE.md budget).
@MainActor
public final class IconCache {
    public static let shared = IconCache()
    private let cache = NSCache<NSString, NSImage>()

    private init() { cache.countLimit = 128 }

    public func icon(for item: AppItem, pointSize: CGFloat, scale: CGFloat = 2) -> NSImage {
        let key = "\(item.id)@\(Int(pointSize * scale))" as NSString
        if let hit = cache.object(forKey: key) { return hit }

        let source =
            item.url.map { NSWorkspace.shared.icon(forFile: $0.path) }
            ?? NSWorkspace.shared.icon(for: .application)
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
