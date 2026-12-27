import Foundation

@MainActor
protocol ClipboardServiceProtocol: AnyObject {
    var items: [ClipboardItem] { get }
    func start()
    func stop()
    func copyToPasteboard(_ item: ClipboardItem)
    func togglePin(_ item: ClipboardItem)
    func remove(_ item: ClipboardItem)
    func clear()
}
