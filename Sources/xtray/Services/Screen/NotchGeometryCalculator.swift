import AppKit

@MainActor
final class NotchGeometryCalculator: NotchGeometryProviding {
    func calculate(for screen: NSScreen? = nil, config: NotchGeometryConfig) -> NotchGeometry {
        let targetScreen = screen
            ?? NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 })
            ?? NSScreen.main
            ?? NSScreen.screens[0]

        let frame = targetScreen.frame
        let safeTop = targetScreen.safeAreaInsets.top
        let hasNotch = safeTop > 0

        let physicalNotchSize = resolvePhysicalNotchSize(for: targetScreen, hasNotch: hasNotch)
        let extraHoverHeight: CGFloat = config.extendedHoverZone ? NotchGeometry.extendedHoverHeight : 0

        let collapsedHitSize = hasNotch
            ? CGSize(width: physicalNotchSize.width, height: physicalNotchSize.height + extraHoverHeight)
            : CGSize(width: NotchGeometry.nonNotchCollapsedWidth + 10, height: NotchGeometry.nonNotchBarHeight + 2 + extraHoverHeight)

        let expandedContentSize = CGSize(width: config.expandedWidth, height: config.expandedHeight)
        let headroom = (hasNotch ? physicalNotchSize.height : NotchGeometry.nonNotchBarHeight) + NotchGeometry.detachedTopGap + 4
        let expandedCanvasSize = CGSize(
            width: expandedContentSize.width + NotchGeometry.shadowPadding * 2,
            height: expandedContentSize.height + headroom + NotchGeometry.shadowPadding
        )

        return NotchGeometry(
            hasNotch: hasNotch,
            screenFrame: frame,
            physicalNotchSize: physicalNotchSize,
            collapsedHitSize: collapsedHitSize,
            expandedCanvasSize: expandedCanvasSize,
            expandedContentSize: expandedContentSize
        )
    }

    private func resolvePhysicalNotchSize(for screen: NSScreen, hasNotch: Bool) -> CGSize {
        guard hasNotch,
              let topLeft = screen.auxiliaryTopLeftArea,
              let topRight = screen.auxiliaryTopRightArea else {
            return CGSize(width: NotchGeometry.nonNotchCollapsedWidth, height: NotchGeometry.nonNotchBarHeight)
        }
        return CGSize(
            width: max(120, topRight.minX - topLeft.maxX),
            height: screen.safeAreaInsets.top
        )
    }
}
