import XCTest
@testable import xtray

final class CarouselSwipeControllerTests: XCTestCase {
    func testSingleContinuousGestureDragsFromFirstToLastTab() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        let pageWidth: CGFloat = 400
        let span = CarouselSwipeController.pageSpan(for: pageWidth)

        controller.beginGesture(pageWidth: pageWidth)

        // While dragging, activeIndex stays frozen (no mid-drag jump), while previewIndex tracks live.
        XCTAssertEqual(controller.updateGesture(deltaX: -span, pageWidth: pageWidth), 1)
        XCTAssertEqual(controller.activeIndex, 0)
        XCTAssertEqual(controller.previewIndex, 1)

        XCTAssertEqual(controller.updateGesture(deltaX: -span, pageWidth: pageWidth), 2)
        XCTAssertEqual(controller.previewIndex, 2)

        XCTAssertEqual(controller.updateGesture(deltaX: -span, pageWidth: pageWidth), 3)
        XCTAssertEqual(controller.previewIndex, 3)

        controller.endGesture(velocityX: 0)
        XCTAssertEqual(controller.activeIndex, 3)
        XCTAssertEqual(controller.dragOffset, 0)
    }

    func testSingleContinuousGestureDragsBackFromLastToFirstTab() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 3)
        let pageWidth: CGFloat = 400
        let span = CarouselSwipeController.pageSpan(for: pageWidth)

        controller.beginGesture(pageWidth: pageWidth)

        XCTAssertEqual(controller.updateGesture(deltaX: span, pageWidth: pageWidth), 2)
        XCTAssertEqual(controller.updateGesture(deltaX: span, pageWidth: pageWidth), 1)
        XCTAssertEqual(controller.updateGesture(deltaX: span, pageWidth: pageWidth), 0)

        controller.endGesture(velocityX: 0)
        XCTAssertEqual(controller.activeIndex, 0)
        XCTAssertEqual(controller.dragOffset, 0)
    }

    func testHoveringPastHalfAndChangingMindReversesCleanly() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        let pageWidth: CGFloat = 400
        let span = CarouselSwipeController.pageSpan(for: pageWidth)

        controller.beginGesture(pageWidth: pageWidth)
        // Cross 55% toward tab 1
        XCTAssertEqual(controller.updateGesture(deltaX: -span * 0.55, pageWidth: pageWidth), 1)
        XCTAssertEqual(controller.activeIndex, 0) // Must NOT mutate activeIndex mid-drag!

        // User changes their mind and pulls back to 30%
        XCTAssertEqual(controller.updateGesture(deltaX: span * 0.25, pageWidth: pageWidth), 0)
        XCTAssertEqual(controller.activeIndex, 0)

        controller.endGesture(velocityX: 0)
        XCTAssertEqual(controller.activeIndex, 0)
        XCTAssertEqual(controller.dragOffset, 0)
    }

    func testScrubbingForwardAndBackInOneGesture() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        let pageWidth: CGFloat = 400
        let span = CarouselSwipeController.pageSpan(for: pageWidth)

        controller.beginGesture(pageWidth: pageWidth)
        XCTAssertEqual(controller.updateGesture(deltaX: -span * 2, pageWidth: pageWidth), 2)
        XCTAssertEqual(controller.updateGesture(deltaX: span, pageWidth: pageWidth), 1)

        controller.endGesture()
        XCTAssertEqual(controller.activeIndex, 1)
        XCTAssertEqual(controller.dragOffset, 0)
    }

    func testSmallDragSnapsBackToStartTab() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 1)
        let pageWidth: CGFloat = 400
        let span = CarouselSwipeController.pageSpan(for: pageWidth)

        controller.beginGesture(pageWidth: pageWidth)
        XCTAssertNil(controller.updateGesture(deltaX: -span * 0.2, pageWidth: pageWidth))

        controller.endGesture(velocityX: 0)
        XCTAssertEqual(controller.activeIndex, 1)
        XCTAssertEqual(controller.dragOffset, 0)
    }

    func testBoundsAndRubberBandResistance() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        let pageWidth: CGFloat = 400

        controller.beginGesture(pageWidth: pageWidth)
        XCTAssertNil(controller.updateGesture(deltaX: 200, pageWidth: pageWidth))
        XCTAssertEqual(controller.activeIndex, 0)
        XCTAssertGreaterThan(controller.dragOffset, 0)

        controller.endGesture()
        XCTAssertEqual(controller.activeIndex, 0)
        XCTAssertEqual(controller.dragOffset, 0)

        controller.selectIndex(99)
        XCTAssertEqual(controller.activeIndex, 3)

        controller.selectIndex(-5)
        XCTAssertEqual(controller.activeIndex, 0)
    }

    func testDecisiveFlickAdvancesOneTab() {
        var controller = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        controller.beginGesture(pageWidth: 400)
        _ = controller.updateGesture(deltaX: -20, pageWidth: 400)
        controller.endGesture(velocityX: -240)
        XCTAssertEqual(controller.activeIndex, 1)
        XCTAssertEqual(controller.dragOffset, 0)
    }

    func testSwipeSensitivityScalesDragDistance() {
        var slow = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        var fast = CarouselSwipeController(tabCount: 4, activeIndex: 0)
        let pageWidth: CGFloat = 400
        let halfSpan = CarouselSwipeController.pageSpan(for: pageWidth) * 0.55

        slow.beginGesture(pageWidth: pageWidth)
        fast.beginGesture(pageWidth: pageWidth)

        XCTAssertNil(slow.updateGesture(deltaX: -halfSpan, pageWidth: pageWidth, sensitivity: 0.5))
        XCTAssertEqual(fast.updateGesture(deltaX: -halfSpan, pageWidth: pageWidth, sensitivity: 2.0), 1)
    }
}
