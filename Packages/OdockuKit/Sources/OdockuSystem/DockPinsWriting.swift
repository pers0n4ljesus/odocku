import OdockuCore

/// Writes the pinned list back to the macOS Dock (`persistent-apps`).
public protocol DockPinsWriting: Sendable {
    /// Returns false when nothing was written (the key is managed by a profile, or the write failed).
    func write(_ pinned: [AppItem]) -> Bool
}
