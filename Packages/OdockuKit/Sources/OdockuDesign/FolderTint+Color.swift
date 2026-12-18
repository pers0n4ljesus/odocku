import OdockuCore
import SwiftUI

extension FolderTint {
    /// SwiftUI colour for a tinted custom folder chip, or `nil` for the default monochrome look.
    public var swiftUIColor: Color? {
        switch self {
        case .none: nil
        case .blue: .blue
        case .indigo: .indigo
        case .purple: .purple
        case .pink: .pink
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .teal: .teal
        case .cyan: .cyan
        }
    }
}
