import Foundation

extension PreviewGrid {
    public enum Direction: Sendable { case left, right, up, down }

    /// Keyboard selection step in the grid (column-major tiles). ← → move along a row and wrap around;
    /// ↑ ↓ switch rows in a 2-row grid. With nothing selected, → ↓ pick the first window and ← ↑ the last.
    public func step(from index: Int?, _ direction: Direction) -> Int? {
        guard count > 0 else { return nil }
        guard let index, index >= 0, index < count else {
            return direction == .right || direction == .down ? 0 : count - 1
        }
        let row = index % rows
        let column = index / rows
        switch direction {
        case .right:
            let next = index + rows
            if next < count { return next }
            return column + 1 < columns ? count - 1 : row  // short last column, else wrap to the first column
        case .left:
            if index - rows >= 0 { return index - rows }
            return min((columns - 1) * rows + row, count - 1)  // wrap to the last column
        case .up, .down:
            guard rows == 2 else { return index }
            let other = column * rows + (1 - row)
            return other < count ? other : index
        }
    }
}
