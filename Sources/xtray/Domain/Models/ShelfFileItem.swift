import Foundation

struct ShelfFileItem: Identifiable, Equatable, Sendable {
    let id: UUID
    let url: URL
    let addedAt: Date
    let isDirectory: Bool
    let fileSizeBytes: Int64?

    init(
        id: UUID = UUID(),
        url: URL,
        addedAt: Date = .now
    ) {
        let standardized = url.standardizedFileURL
        self.id = id
        self.url = standardized
        self.addedAt = addedAt

        let values = try? standardized.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey])
        self.isDirectory = values?.isDirectory ?? false
        self.fileSizeBytes = values?.fileSize.map { Int64($0) }
    }

    var name: String {
        url.lastPathComponent.isEmpty ? url.path : url.lastPathComponent
    }

    var fileExtension: String {
        url.pathExtension.lowercased()
    }

    var isImage: Bool {
        ["png", "jpg", "jpeg", "heic", "heif", "webp", "gif", "tiff", "tif", "bmp"].contains(fileExtension)
    }

    var subtitle: String {
        subtitle(language: .ru)
    }

    func subtitle(language: AppLanguage) -> String {
        if isDirectory { return L10n.string(for: .shelfFolder, language: language) }
        let ext = fileExtension.isEmpty ? L10n.string(for: .shelfFile, language: language) : fileExtension.uppercased()
        guard let bytes = fileSizeBytes, bytes >= 0 else { return ext }
        return "\(ext) · \(Self.formatBytes(bytes))"
    }

    var existsOnDisk: Bool {
        FileManager.default.fileExists(atPath: url.path)
    }

    private static func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useBytes, .useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
