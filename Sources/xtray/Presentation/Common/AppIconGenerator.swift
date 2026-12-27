import AppKit
import SwiftUI

enum AppIconGenerator {
    /// Renders custom drawing into a concrete RGBA `NSBitmapImageRep` without force unwraps
    /// so macOS Dock, Finder, and menus always receive real pixels.
    @MainActor
    static func renderBitmap(
        pixelSize: Int,
        logicalSize: NSSize? = nil,
        draw: (NSRect) -> Void
    ) -> NSImage {
        let size = logicalSize ?? NSSize(width: pixelSize, height: pixelSize)
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelSize,
            pixelsHigh: pixelSize,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ), let context = NSGraphicsContext(bitmapImageRep: rep) else {
            return NSImage(size: size)
        }
        rep.size = size

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        draw(NSRect(origin: .zero, size: size))
        NSGraphicsContext.restoreGraphicsState()

        let image = NSImage(size: size)
        image.addRepresentation(rep)
        return image
    }

    @MainActor
    static func makeIcon(accentColor: Color, size: Int = 512) -> NSImage {
        renderBitmap(pixelSize: size) { bounds in
            let inset = bounds.width * 0.08
            let rect = bounds.insetBy(dx: inset, dy: inset)
            let cornerRadius = rect.width * 0.24
            let bgPath = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)

            let top = NSColor(srgbRed: 0.16, green: 0.16, blue: 0.20, alpha: 1.0)
            let bottom = NSColor(srgbRed: 0.05, green: 0.05, blue: 0.07, alpha: 1.0)
            if let gradient = NSGradient(starting: bottom, ending: top) {
                gradient.draw(in: bgPath, angle: 90)
            }

            NSColor.white.withAlphaComponent(0.22).setStroke()
            bgPath.lineWidth = bounds.width * 0.015
            bgPath.stroke()

            let capsuleW = rect.width * 0.52
            let capsuleH = rect.height * 0.30
            let capsuleRect = NSRect(
                x: rect.midX - capsuleW / 2,
                y: rect.midY - capsuleH / 2,
                width: capsuleW,
                height: capsuleH
            )
            let capsulePath = NSBezierPath(
                roundedRect: capsuleRect,
                xRadius: capsuleH / 2,
                yRadius: capsuleH / 2
            )

            NSColor.white.withAlphaComponent(0.94).setFill()
            capsulePath.fill()
        }
    }

    @MainActor
    static func applyDockIcon(accentColor: Color) {
        let icon = makeIcon(accentColor: accentColor)
        NSApp.applicationIconImage = icon
        NSApp.dockTile.contentView = nil
        NSApp.dockTile.display()
    }
}
