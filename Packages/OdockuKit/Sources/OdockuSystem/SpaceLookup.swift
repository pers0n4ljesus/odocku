import CoreGraphics
import Foundation

/// Private SkyLight lookups: which Spaces a window belongs to, and which Spaces are showing. Used to tell
/// windows on other Spaces from closed-but-retained buffers and from ordered-out windows on the visible Space,
/// all of which CG lists as off-screen. Resolved with `dlsym`; nil if unavailable.
@MainActor
enum SpaceLookup {
    /// kCGSAllSpacesMask: current, other and fullscreen Spaces.
    private static let allSpacesMask: Int32 = 7

    private typealias ConnectionFn = @convention(c) () -> Int32
    private typealias CopySpacesFn = @convention(c) (Int32, Int32, CFArray) -> Unmanaged<CFArray>?
    private typealias CopyDisplaySpacesFn = @convention(c) (Int32) -> Unmanaged<CFArray>?

    private static let handle = UnsafeMutableRawPointer(bitPattern: -2)  // RTLD_DEFAULT

    private static let connection: Int32? = {
        guard let symbol = dlsym(handle, "SLSMainConnectionID") ?? dlsym(handle, "CGSMainConnectionID") else { return nil }
        return unsafeBitCast(symbol, to: ConnectionFn.self)()
    }()

    private static let copySpaces: CopySpacesFn? = {
        guard let symbol = dlsym(handle, "SLSCopySpacesForWindows") ?? dlsym(handle, "CGSCopySpacesForWindows")
        else { return nil }
        return unsafeBitCast(symbol, to: CopySpacesFn.self)
    }()

    private static let copyDisplaySpaces: CopyDisplaySpacesFn? = {
        guard let symbol = dlsym(handle, "SLSCopyManagedDisplaySpaces") ?? dlsym(handle, "CGSCopyManagedDisplaySpaces")
        else { return nil }
        return unsafeBitCast(symbol, to: CopyDisplaySpacesFn.self)
    }()

    /// The Spaces `windowID` is on (empty = none: a closed-but-retained buffer).
    static func spaces(of windowID: UInt32) -> Set<UInt64>? {
        guard let connection, let copySpaces else { return nil }
        let ids = [NSNumber(value: windowID)] as CFArray
        guard let spaces = copySpaces(connection, allSpacesMask, ids)?.takeRetainedValue() as? [NSNumber] else {
            return nil
        }
        return Set(spaces.map(\.uint64Value))
    }

    /// The Space showing on each display right now (one per display, or one shared when displays
    /// don't have separate Spaces).
    static func visibleSpaceIDs() -> Set<UInt64>? {
        guard let connection, let copyDisplaySpaces,
            let displays = copyDisplaySpaces(connection)?.takeRetainedValue() as? [[String: Any]]
        else { return nil }
        let ids = displays.compactMap { display in
            ((display["Current Space"] as? [String: Any])?["id64"] as? NSNumber)?.uint64Value
        }
        return ids.isEmpty ? nil : Set(ids)
    }
}
