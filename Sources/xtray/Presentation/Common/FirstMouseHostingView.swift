import AppKit
import SwiftUI

/// Hosting view that always accepts the first mouse click even when the non-activating
/// NSPanel is not yet key, eliminating dropped clicks on small buttons and icons.
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }
}

/// Centralized minimum clickable hit-target sizes (Apple HIG friendly) so small visual
/// icons and dots remain easy and reliable to click.
enum HitTargetMetrics {
    static let minimumInteractiveSize: CGFloat = 24
    static let headerButtonSize: CGFloat = 28
    static let rowActionButtonSize: CGFloat = 26
    static let mediaOrTimerPrimarySize: CGFloat = 34
    static let mediaOrTimerSecondarySize: CGFloat = 30
    static let navDotHitWidth: CGFloat = 24
    static let navDotHitHeight: CGFloat = 24
}
