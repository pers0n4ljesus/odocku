import CoreGraphics

/// Reports global pointer movement so a hot corner can be detected. Needs no permission.
@MainActor
public protocol HotCornerService: AnyObject {
    var isRunning: Bool { get }
    /// `onMove` receives the pointer in global y-up coordinates on every mouse move, including over our own panels.
    func start(onMove: @escaping @MainActor (CGPoint) -> Void)
    func stop()
}
