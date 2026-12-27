import CoreGraphics
import Foundation

/// Pure, testable state machine for continuous horizontal carousel swiping.
/// Keeps `activeIndex` steady during the drag so hovering near 50% and reversing
/// never causes a visual jump or fake page-flip animation; snaps cleanly on release.
struct CarouselSwipeController: Equatable, Sendable {
    let tabCount: Int
    private(set) var activeIndex: Int
    /// Current horizontal pixel offset relative to `activeIndex * pageWidth`.
    private(set) var dragOffset: CGFloat = 0

    private var gestureStartIndex: Int = 0
    private var gestureAccumulatedX: CGFloat = 0
    private var lastBoundedPage: CGFloat = 0
    private var lastPageWidth: CGFloat = 360
    private var isDragging = false

    static func pageSpan(for pageWidth: CGFloat) -> CGFloat {
        max(140, min(220, pageWidth * 0.42))
    }

    static let flickVelocityThreshold: CGFloat = 180

    init(tabCount: Int, activeIndex: Int = 0) {
        self.tabCount = max(1, tabCount)
        self.activeIndex = max(0, min(max(0, tabCount - 1), activeIndex))
        self.lastBoundedPage = CGFloat(self.activeIndex)
    }

    /// The virtual fractional page position while dragging (e.g. `1.45`).
    var continuousPagePosition: CGFloat {
        isDragging ? lastBoundedPage : CGFloat(activeIndex)
    }

    /// The nearest tab index under the user's fingers right now (for dot preview only).
    var previewIndex: Int {
        max(0, min(tabCount - 1, Int(continuousPagePosition.rounded())))
    }

    mutating func beginGesture(pageWidth: CGFloat) {
        lastPageWidth = max(120, pageWidth)
        gestureStartIndex = activeIndex
        gestureAccumulatedX = 0
        lastBoundedPage = CGFloat(activeIndex)
        dragOffset = 0
        isDragging = true
    }

    /// Feeds incremental horizontal scroll delta (negative = swipe left = move toward last tab).
    /// Returns the newly crossed preview page index if the nearest page changed during the drag.
    @discardableResult
    mutating func updateGesture(deltaX: CGFloat, pageWidth: CGFloat, sensitivity: CGFloat = 1.0) -> Int? {
        if !isDragging {
            beginGesture(pageWidth: pageWidth)
        }
        let previousPreview = previewIndex
        lastPageWidth = max(120, pageWidth)
        let clampedSensitivity = max(0.3, min(3.0, sensitivity))
        gestureAccumulatedX += deltaX * clampedSensitivity

        let span = Self.pageSpan(for: lastPageWidth)
        let rawPage = CGFloat(gestureStartIndex) - (gestureAccumulatedX / span)
        let maxPage = CGFloat(tabCount - 1)

        if rawPage < 0 {
            lastBoundedPage = rawPage * 0.28
        } else if rawPage > maxPage {
            lastBoundedPage = maxPage + (rawPage - maxPage) * 0.28
        } else {
            lastBoundedPage = rawPage
        }

        // Keep `activeIndex` frozen during the drag so `offset` is strictly continuous.
        dragOffset = (CGFloat(activeIndex) - lastBoundedPage) * lastPageWidth

        let currentPreview = previewIndex
        return currentPreview != previousPreview ? currentPreview : nil
    }

    /// Ends the gesture and snaps cleanly onto the final page.
    mutating func endGesture(velocityX: CGFloat = 0) {
        guard isDragging else { return }

        let maxIndex = tabCount - 1
        var target = previewIndex

        if abs(velocityX) > Self.flickVelocityThreshold {
            let dir = velocityX < 0 ? 1 : -1
            let next = target + dir
            if next >= 0 && next <= maxIndex {
                target = next
            }
        }

        activeIndex = max(0, min(maxIndex, target))
        lastBoundedPage = CGFloat(activeIndex)
        dragOffset = 0
        gestureAccumulatedX = 0
        isDragging = false
    }

    mutating func selectIndex(_ index: Int) {
        activeIndex = max(0, min(tabCount - 1, index))
        lastBoundedPage = CGFloat(activeIndex)
        dragOffset = 0
        gestureAccumulatedX = 0
        isDragging = false
    }

    mutating func step(by delta: Int) {
        selectIndex(activeIndex + delta)
    }
}
