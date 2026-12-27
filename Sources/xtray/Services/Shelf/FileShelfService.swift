import AppKit
import Foundation

@MainActor
final class FileShelfService: ObservableObject, FileShelfServiceProtocol {
    @Published private(set) var items: [ShelfFileItem] = []

    private let defaults: UserDefaults
    private let storageKey = "shelfFileURLs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        loadPersistedItems()
    }

    func add(urls: [URL]) {
        guard !urls.isEmpty else { return }

        var changed = false
        for rawURL in urls {
            let url = rawURL.standardizedFileURL
            guard url.isFileURL else { continue }
            guard FileManager.default.fileExists(atPath: url.path) else { continue }

            // Move existing reference to top instead of duplicating.
            items.removeAll { $0.url == url }
            items.insert(ShelfFileItem(url: url, addedAt: .now), at: 0)
            changed = true
        }

        if changed {
            persistItems()
        }
    }

    func remove(_ item: ShelfFileItem) {
        items.removeAll { $0.id == item.id }
        persistItems()
    }

    func clear() {
        items.removeAll()
        persistItems()
    }

    func open(_ item: ShelfFileItem) {
        NSWorkspace.shared.open(item.url)
    }

    func revealInFinder(_ item: ShelfFileItem) {
        NSWorkspace.shared.activateFileViewerSelecting([item.url])
    }

    private func loadPersistedItems() {
        guard let paths = defaults.array(forKey: storageKey) as? [String] else { return }
        items = paths
            .map { URL(fileURLWithPath: $0).standardizedFileURL }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
            .map { ShelfFileItem(url: $0, addedAt: .now) }
    }

    private func persistItems() {
        let paths = items.map(\.url.path)
        defaults.set(paths, forKey: storageKey)
    }
}
