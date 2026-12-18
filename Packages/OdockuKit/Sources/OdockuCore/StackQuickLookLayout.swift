import Foundation

/// Pure placement and keyboard-navigation logic for the inline stack Quick Look preview
/// (overlay-local points, y down).
public enum StackQuickLookLayout {
    public struct Placement: Equatable, Sendable {
        public let x: Double
        public let y: Double
        public let width: Double
        public let height: Double

        public init(x: Double, y: Double, width: Double, height: Double) {
            self.x = x
            self.y = y
            self.width = width
            self.height = height
        }
    }

    public static func place(
        screen: (width: Double, height: Double),
        stackFrame: (x: Double, y: Double, width: Double, height: Double),
        stackSide: PreviewPanelLayout.Side,
        ringCenter: (x: Double, y: Double),
        platterRadius: Double,
        preferredSize: (width: Double, height: Double),
        gap: Double,
        margin: Double
    ) -> Placement {
        let width = min(preferredSize.width, max(160, screen.width - 2 * margin))
        let height = min(preferredSize.height, max(160, screen.height - 2 * margin))

        let centeredY = stackFrame.y + stackFrame.height / 2 - height / 2
        let maxY = max(margin, screen.height - margin - height)
        let y = min(max(centeredY, margin), maxY)

        let farX: Double
        let oppX: Double
        let farRoom: Double
        let oppRoom: Double
        switch stackSide {
        case .trailing:
            farX = stackFrame.x + stackFrame.width + gap
            farRoom = screen.width - margin - farX
            oppX = ringCenter.x - platterRadius - gap - width
            oppRoom = (ringCenter.x - platterRadius - gap) - margin
        case .leading:
            farX = stackFrame.x - gap - width
            farRoom = (stackFrame.x - gap) - margin
            oppX = ringCenter.x + platterRadius + gap
            oppRoom = screen.width - margin - oppX
        }

        let maxX = max(margin, screen.width - margin - width)
        let x: Double
        if farX >= margin, farX + width <= screen.width - margin {
            x = farX
        } else if oppX >= margin, oppX + width <= screen.width - margin {
            x = oppX
        } else {
            let preferred = farRoom >= oppRoom ? farX : oppX
            x = min(max(preferred, margin), maxX)
        }

        return Placement(x: x, y: y, width: width, height: height)
    }

    public static func nextIndex(
        current: Int?,
        count: Int,
        direction: PreviewGrid.Direction,
        columns: Int,
        isGrid: Bool
    ) -> Int? {
        guard count > 0 else { return nil }
        guard let current else { return 0 }
        let i = min(max(current, 0), count - 1)
        if isGrid {
            let cols = max(1, columns)
            switch direction {
            case .left: return max(0, i - 1)
            case .right: return min(count - 1, i + 1)
            case .up: return max(0, i - cols)
            case .down: return min(count - 1, i + cols)
            }
        } else {
            switch direction {
            case .up, .right: return min(count - 1, i + 1)
            case .down, .left: return max(0, i - 1)
            }
        }
    }
}
