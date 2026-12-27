import AppKit

struct NotchGeometryConfig: Sendable {
    let expandedWidth: CGFloat
    let expandedHeight: CGFloat
    let extendedHoverZone: Bool
}

struct NotchGeometry: Sendable {
    static let detachedTopGap: CGFloat = 6
    static let nonNotchTopOffset: CGFloat = 8
    static let nonNotchBarHeight: CGFloat = 26
    static let nonNotchCollapsedWidth: CGFloat = 150
    static let shadowPadding: CGFloat = 20
    static let extendedHoverHeight: CGFloat = 8

    let hasNotch: Bool
    let screenFrame: NSRect
    let physicalNotchSize: CGSize
    let collapsedHitSize: CGSize
    let expandedCanvasSize: CGSize
    let expandedContentSize: CGSize

    var notchHeight: CGFloat {
        hasNotch ? physicalNotchSize.height : Self.nonNotchBarHeight
    }

    var detachedCardTopOffset: CGFloat {
        notchHeight + Self.detachedTopGap
    }

    func panelFrame(for size: CGSize) -> NSRect {
        let topOffset: CGFloat = hasNotch ? 0 : Self.nonNotchTopOffset
        let originX = (screenFrame.midX - size.width / 2).rounded()
        let originY = (screenFrame.maxY - size.height - topOffset).rounded()
        return NSRect(x: originX, y: originY, width: size.width, height: size.height)
    }

    func detachedCardFrame() -> NSRect {
        let base = panelFrame(for: expandedContentSize)
        return NSRect(
            x: base.origin.x,
            y: base.origin.y - detachedCardTopOffset,
            width: expandedContentSize.width,
            height: expandedContentSize.height
        )
    }
}

@MainActor
protocol NotchGeometryProviding: AnyObject {
    func calculate(for screen: NSScreen?, config: NotchGeometryConfig) -> NotchGeometry
}
