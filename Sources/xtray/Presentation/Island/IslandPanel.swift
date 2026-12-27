import AppKit

final class IslandPanel: NSPanel {
    /// Turned on only while expanded so search and converter TextFields can accept typing
    /// without stealing focus on hover while collapsed.
    var allowKeyFocus = false

    override var canBecomeKey: Bool { allowKeyFocus }
    override var canBecomeMain: Bool { false }
}
