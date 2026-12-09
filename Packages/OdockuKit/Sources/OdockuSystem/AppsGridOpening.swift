/// Opens the macOS app grid (Launchpad's replacement).
@MainActor
public protocol AppsGridOpening {
    /// False when it can't (no Accessibility grant, Spotlight shortcut disabled); the caller falls back.
    func open() -> Bool
}
