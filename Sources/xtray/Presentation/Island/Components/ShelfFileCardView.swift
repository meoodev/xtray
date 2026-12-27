import AppKit
import ImageIO
import SwiftUI

struct ShelfFileCardView: View {
    let item: ShelfFileItem
    @ObservedObject var settings: AppSettings
    let isHovered: Bool
    let onOpen: () -> Void
    let onReveal: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            // Native NSDraggingSource overlay wraps the left card body so drag-out
            // supports strict copy mode and auto-removal after successful drop.
            HStack(spacing: 10) {
                FileThumbnailView(item: item)
                    .frame(width: 30, height: 30)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(settings.primaryTextColor)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    Text(item.existsOnDisk ? item.subtitle(language: settings.appLanguage) : settings.tr(.fileMissing))
                        .font(.system(size: 10))
                        .foregroundStyle(item.existsOnDisk ? settings.mutedTextColor : Color.orange.opacity(0.75))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .overlay(
                ShelfFileDragSource(
                    url: item.url,
                    copyOnly: settings.shelfCopyOnDragOut,
                    onDoubleClick: onOpen,
                    onDragCompleted: { succeeded in
                        if succeeded && settings.shelfAutoRemoveOnDragOut {
                            onRemove()
                        }
                    }
                )
            )

            if isHovered {
                HStack(spacing: 4) {
                    Button(action: onReveal) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(settings.secondaryTextColor)
                            .frame(width: HitTargetMetrics.rowActionButtonSize, height: HitTargetMetrics.rowActionButtonSize)
                            .background(settings.controlFillColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(settings.tr(.revealInFinder))

                    Button(action: onRemove) {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(settings.secondaryTextColor)
                            .frame(width: HitTargetMetrics.rowActionButtonSize, height: HitTargetMetrics.rowActionButtonSize)
                            .background(settings.controlFillColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(settings.tr(.delete))
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isHovered ? settings.cardHoverBackground : settings.cardBackground)
        )
    }
}

private struct ShelfFileDragSource: NSViewRepresentable {
    let url: URL
    let copyOnly: Bool
    let onDoubleClick: () -> Void
    let onDragCompleted: (Bool) -> Void

    func makeNSView(context: Context) -> DragSourceNSView {
        let view = DragSourceNSView()
        update(view)
        return view
    }

    func updateNSView(_ nsView: DragSourceNSView, context: Context) {
        update(nsView)
    }

    private func update(_ view: DragSourceNSView) {
        view.fileURL = url
        view.copyOnly = copyOnly
        view.onDoubleClick = onDoubleClick
        view.onDragCompleted = onDragCompleted
    }
}

private final class DragSourceNSView: NSView, NSDraggingSource {
    var fileURL: URL?
    var copyOnly = false
    var onDoubleClick: (() -> Void)?
    var onDragCompleted: ((Bool) -> Void)?

    private var mouseDownPoint: NSPoint?

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            onDoubleClick?()
            return
        }
        mouseDownPoint = convert(event.locationInWindow, from: nil)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let url = fileURL, let start = mouseDownPoint else { return }
        let current = convert(event.locationInWindow, from: nil)
        let distance = hypot(current.x - start.x, current.y - start.y)
        guard distance >= 4 else { return }

        mouseDownPoint = nil

        let draggingItem = NSDraggingItem(pasteboardWriter: url as NSURL)
        let icon = NSWorkspace.shared.icon(forFile: url.path)
        icon.size = NSSize(width: 40, height: 40)
        let frame = NSRect(x: current.x - 20, y: current.y - 20, width: 40, height: 40)
        draggingItem.setDraggingFrame(frame, contents: icon)

        beginDraggingSession(with: [draggingItem], event: event, source: self)
    }

    override func mouseUp(with event: NSEvent) {
        mouseDownPoint = nil
    }

    func draggingSession(
        _ session: NSDraggingSession,
        sourceOperationMaskFor context: NSDraggingContext
    ) -> NSDragOperation {
        copyOnly ? [.copy] : [.copy, .move, .link]
    }

    func draggingSession(
        _ session: NSDraggingSession,
        endedAt screenPoint: NSPoint,
        operation: NSDragOperation
    ) {
        let succeeded = operation != []
        Task { @MainActor [weak self] in
            self?.onDragCompleted?(succeeded)
        }
    }
}

private struct FileThumbnailView: View {
    let item: ShelfFileItem

    var body: some View {
        let image = Self.resolvePreview(for: item)
        Image(nsImage: image)
            .resizable()
            .aspectRatio(contentMode: item.isImage ? .fill : .fit)
            .frame(width: 30, height: 30)
            .clipShape(RoundedRectangle(cornerRadius: item.isImage ? 6 : 4, style: .continuous))
    }

    private static func resolvePreview(for item: ShelfFileItem) -> NSImage {
        if item.isImage, item.existsOnDisk, let thumb = createThumbnail(at: item.url, maxPixelSize: 96) {
            return thumb
        }
        return NSWorkspace.shared.icon(forFile: item.url.path)
    }

    private static func createThumbnail(at url: URL, maxPixelSize: Int) -> NSImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
    }
}
