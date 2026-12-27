import SwiftUI
import XCTest
@testable import xtray

final class ClickTargetAndFocusTests: XCTestCase {
    @MainActor
    func testHostingViewAcceptsFirstMouseClick() {
        let hostingView = FirstMouseHostingView(rootView: EmptyView())
        XCTAssertTrue(hostingView.acceptsFirstMouse(for: nil))
    }

    func testAllHitTargetsMeetMinimumSize() {
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.minimumInteractiveSize, 24)
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.headerButtonSize, HitTargetMetrics.minimumInteractiveSize)
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.rowActionButtonSize, HitTargetMetrics.minimumInteractiveSize)
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.mediaOrTimerPrimarySize, HitTargetMetrics.minimumInteractiveSize)
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.mediaOrTimerSecondarySize, HitTargetMetrics.minimumInteractiveSize)
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.navDotHitWidth, HitTargetMetrics.minimumInteractiveSize)
        XCTAssertGreaterThanOrEqual(HitTargetMetrics.navDotHitHeight, HitTargetMetrics.minimumInteractiveSize)
    }

    @MainActor
    func testRapidTimerToggleAndPresetClicksRemainConsistent() {
        let timer = FocusTimerService()
        timer.selectPreset(minutes: 25)
        XCTAssertFalse(timer.isRunning)

        // Rapid clicks must alternate state cleanly without dropping clicks.
        timer.toggle()
        XCTAssertTrue(timer.isRunning)
        timer.toggle()
        XCTAssertFalse(timer.isRunning)
        timer.toggle()
        XCTAssertTrue(timer.isRunning)

        // Switching preset stops the timer and resets duration immediately.
        timer.selectPreset(minutes: 5)
        XCTAssertFalse(timer.isRunning)
        XCTAssertEqual(timer.totalSeconds, 300)
        XCTAssertEqual(timer.remainingSeconds, 300)

        timer.start()
        XCTAssertTrue(timer.isRunning)
        timer.reset()
        XCTAssertFalse(timer.isRunning)
        XCTAssertEqual(timer.remainingSeconds, 300)
    }

    func testDetachedCardFrameMatchesExpandedSizeBelowNotch() {
        let geometry = NotchGeometry(
            hasNotch: true,
            screenFrame: NSRect(x: 0, y: 0, width: 1470, height: 956),
            physicalNotchSize: CGSize(width: 180, height: 32),
            collapsedHitSize: CGSize(width: 180, height: 40),
            expandedCanvasSize: CGSize(width: 460, height: 372),
            expandedContentSize: CGSize(width: 420, height: 310)
        )

        let card = geometry.detachedCardFrame()
        XCTAssertEqual(card.width, 420)
        XCTAssertEqual(card.height, 310)
        // Top of the card sits strictly below notch (32) + gap (6).
        XCTAssertEqual(card.maxY, 956 - (32 + NotchGeometry.detachedTopGap))
        // Horizontally centered.
        XCTAssertEqual(card.midX, 735, accuracy: 1.0)
    }
}
