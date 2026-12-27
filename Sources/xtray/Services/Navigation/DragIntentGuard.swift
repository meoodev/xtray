import Foundation

/// Prevents stale macOS `.drag` pasteboard contents from hijacking clicks on buttons
/// (e.g., clicking Play on the Focus timer) and falsely switching to the Files tab.
enum DragIntentGuard {
    static func shouldAutoSwitchToFiles(
        isExpanded: Bool,
        isLocalEvent: Bool,
        isPointerInsideCollapsedNotch: Bool,
        dragPasteboardHasFreshFile: Bool
    ) -> Bool {
        // Never hijack tab selection while the island is already open;
        // real external Finder drops are handled exclusively by DropTargetContainerView.draggingEntered.
        guard !isExpanded else { return false }
        // Internal app clicks/drags must never trigger the Files shelf.
        guard !isLocalEvent else { return false }
        // Only react when an actual fresh file drag enters the collapsed notch area.
        return isPointerInsideCollapsedNotch && dragPasteboardHasFreshFile
    }
}
