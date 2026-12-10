import CoreGraphics
import Foundation
import OdockuCore
import OdockuDesign

/// Menu aim state: fed pointer moves while a stack is open, it says whether the pointer is heading into the
/// stack panel. A one-shot task (not a polling timer) ends the aim once the pointer stops for `aimGrace`.
@MainActor
final class StackAimTracker {
    private(set) var isAiming = false
    /// Called when aiming ends (pointer turned away or paused): a held-back hover can apply.
    var onSettle: (() -> Void)?
    private var previous: CGPoint?
    private var graceTask: Task<Void, Never>?

    /// A pointer move to `point`; `panel` is the open stack's frame in the same space, nil when none is open.
    func move(to point: CGPoint, panel: CGRect?) {
        graceTask?.cancel()
        graceTask = nil
        let last = previous
        previous = point
        guard let panel, let last, StackAim.isHeading(from: last, to: point, panel: panel) else {
            let wasAiming = isAiming
            isAiming = false
            if wasAiming || panel != nil { onSettle?() }
            return
        }
        isAiming = true
        graceTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(GlassTokens.Stack.aimGrace))
            guard !Task.isCancelled, let self else { return }
            self.isAiming = false
            self.onSettle?()
        }
    }

    func reset() {
        graceTask?.cancel()
        graceTask = nil
        previous = nil
        isAiming = false
    }
}
