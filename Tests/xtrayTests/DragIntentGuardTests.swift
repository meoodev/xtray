import XCTest
@testable import xtray

final class DragIntentGuardTests: XCTestCase {
    func testClickingOrDraggingInsideExpandedIslandNeverSwitchesToFiles() {
        // Reproduces the Focus timer Play button bug when `.drag` pasteboard still holds a stale file.
        let shouldSwitch = DragIntentGuard.shouldAutoSwitchToFiles(
            isExpanded: true,
            isLocalEvent: true,
            isPointerInsideCollapsedNotch: true,
            dragPasteboardHasFreshFile: true
        )
        XCTAssertFalse(shouldSwitch)
    }

    func testGlobalDragWhileExpandedDoesNotHijackTabViaMouseMonitor() {
        let shouldSwitch = DragIntentGuard.shouldAutoSwitchToFiles(
            isExpanded: true,
            isLocalEvent: false,
            isPointerInsideCollapsedNotch: true,
            dragPasteboardHasFreshFile: true
        )
        XCTAssertFalse(shouldSwitch)
    }

    func testStaleDragPasteboardWhenCollapsedDoesNotOpenFiles() {
        let shouldSwitch = DragIntentGuard.shouldAutoSwitchToFiles(
            isExpanded: false,
            isLocalEvent: false,
            isPointerInsideCollapsedNotch: true,
            dragPasteboardHasFreshFile: false
        )
        XCTAssertFalse(shouldSwitch)
    }

    func testFreshExternalFileDragOverCollapsedNotchOpensFiles() {
        let shouldSwitch = DragIntentGuard.shouldAutoSwitchToFiles(
            isExpanded: false,
            isLocalEvent: false,
            isPointerInsideCollapsedNotch: true,
            dragPasteboardHasFreshFile: true
        )
        XCTAssertTrue(shouldSwitch)
    }

    func testLocalEventWhenCollapsedNeverTriggersFiles() {
        let shouldSwitch = DragIntentGuard.shouldAutoSwitchToFiles(
            isExpanded: false,
            isLocalEvent: true,
            isPointerInsideCollapsedNotch: true,
            dragPasteboardHasFreshFile: true
        )
        XCTAssertFalse(shouldSwitch)
    }
}
