import SwiftUI

/// Centralized motion and geometry tokens so every control, tab switch,
/// segmented picker, and expandable card across the island and settings
/// shares one consistent feel.
enum UITheme {
    /// Unified interactive spring used for all tabs, pickers, dots, and cards.
    static let controlAnimation: Animation = .spring(response: 0.28, dampingFraction: 0.86)
    /// Subtle fade/scroll reveal animation.
    static let fadeAnimation: Animation = .easeOut(duration: 0.18)

    static let cardRadius: CGFloat = 14
    static let rowCardRadius: CGFloat = 10
    static let controlRadius: CGFloat = 8
    static let inputRadius: CGFloat = 7
}
