import AppKit

/// Native AppKit drop container so Finder drags over the non-activating NSPanel
/// work reliably without fighting SwiftUI's `.onDrop` modifier.
final class DropTargetContainerView: NSView {
    var onDragTargetedChange: ((Bool) -> Void)?
    var onFilesDropped: (([URL]) -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.fileURL])
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        registerForDraggedTypes([.fileURL])
    }

    private func extractURLs(from draggingInfo: NSDraggingInfo) -> [URL] {
        let pasteboard = draggingInfo.draggingPasteboard
        guard let urls = pasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) as? [URL] else {
            return []
        }
        return urls.filter(\.isFileURL)
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        let hasFiles = !extractURLs(from: sender).isEmpty
        guard hasFiles else { return [] }
        onDragTargetedChange?(true)
        return .link
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        let hasFiles = !extractURLs(from: sender).isEmpty
        return hasFiles ? .link : []
    }

    override func draggingExited(_ sender: NSDraggingInfo?) {
        onDragTargetedChange?(false)
    }

    override func draggingEnded(_ sender: NSDraggingInfo) {
        onDragTargetedChange?(false)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        onDragTargetedChange?(false)
        let urls = extractURLs(from: sender)
        guard !urls.isEmpty else { return false }
        onFilesDropped?(urls)
        return true
    }
}
