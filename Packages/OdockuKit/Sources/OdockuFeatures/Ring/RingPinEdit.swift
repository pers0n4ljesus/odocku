import OdockuCore

/// A change to the pinned list requested from the ring (drag, drop).
enum RingPinEdit: Equatable {
    case move(String, to: Int)
    /// `atGap` indexes the pinned list as it was before the edit.
    case insert([AppItem], atGap: Int)
    case remove(String)
}
