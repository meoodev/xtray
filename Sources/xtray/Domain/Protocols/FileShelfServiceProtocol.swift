import Foundation

@MainActor
protocol FileShelfServiceProtocol: AnyObject {
    var items: [ShelfFileItem] { get }
    func add(urls: [URL])
    func remove(_ item: ShelfFileItem)
    func clear()
    func open(_ item: ShelfFileItem)
    func revealInFinder(_ item: ShelfFileItem)
}
