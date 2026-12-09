import CoreGraphics
import Foundation

/// Private SkyLight lookup: does a window belong to any Space? Used to tell windows on other Spaces from
/// closed-but-retained buffers, which CG also lists as off-screen. Resolved with `dlsym`; nil if unavailable.
@MainActor
enum SpaceLookup {
    /// kCGSAllSpacesMask: current, other and fullscreen Spaces.
    private static let allSpacesMask: Int32 = 7

    private typealias ConnectionFn = @convention(c) () -> Int32
    private typealias CopySpacesFn = @convention(c) (Int32, Int32, CFArray) -> Unmanaged<CFArray>?

    private static let functions: (connection: Int32, copySpaces: CopySpacesFn)? = {
        let handle = UnsafeMutableRawPointer(bitPattern: -2) // RTLD_DEFAULT
        guard let connection = dlsym(handle, "SLSMainConnectionID") ?? dlsym(handle, "CGSMainConnectionID"),
              let copy = dlsym(handle, "SLSCopySpacesForWindows") ?? dlsym(handle, "CGSCopySpacesForWindows")
        else { return nil }
        return (unsafeBitCast(connection, to: ConnectionFn.self)(), unsafeBitCast(copy, to: CopySpacesFn.self))
    }()

    static func isOnAnySpace(_ windowID: UInt32) -> Bool? {
        guard let functions else { return nil }
        let ids = [NSNumber(value: windowID)] as CFArray
        guard let spaces = functions.copySpaces(functions.connection, allSpacesMask, ids)?.takeRetainedValue()
        else { return nil }
        return CFArrayGetCount(spaces) > 0
    }
}
