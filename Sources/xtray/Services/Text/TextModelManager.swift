import Foundation

protocol ModelDownloading: Sendable {
    func download(from url: URL, to destination: URL, onProgress: @escaping @Sendable (Double) -> Void) async throws
}

struct URLSessionModelDownloader: ModelDownloading {
    func download(from url: URL, to destination: URL, onProgress: @escaping @Sendable (Double) -> Void) async throws {
        onProgress(0.1)
        let (tempURL, response) = try await URLSession.shared.download(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw TextTabError.processFailed("Model download failed (HTTP \(code)).")
        }
        let parent = destination.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.moveItem(at: tempURL, to: destination)
        onProgress(1.0)
    }
}

/// Resolves local storage locations, on-demand downloads, and installation status for `tinyasr` and `tinytranslate`.
struct TextModelManager: Sendable {
    let baseDirectory: URL
    private let downloader: ModelDownloading

    init(baseDirectory: URL? = nil, downloader: ModelDownloading = URLSessionModelDownloader()) {
        if let baseDirectory {
            self.baseDirectory = baseDirectory
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support", isDirectory: true)
            self.baseDirectory = appSupport
                .appendingPathComponent("xtray", isDirectory: true)
                .appendingPathComponent("models", isDirectory: true)
        }
        self.downloader = downloader
    }

    func directory(for kind: TextModelKind) -> URL {
        baseDirectory.appendingPathComponent(kind.folderName, isDirectory: true)
    }

    func binaryPath(for kind: TextModelKind) -> URL {
        directory(for: kind).appendingPathComponent(kind.rawValue, isDirectory: false)
    }

    func modelFileURL(for kind: TextModelKind, language: TextLanguage) -> URL {
        switch kind {
        case .tinyasr:
            let pack = Self.asrPackName(for: language)
            return directory(for: kind).appendingPathComponent("\(pack).tzf", isDirectory: false)
        case .tinytranslate:
            let code = (language == .auto) ? "en" : language.rawValue
            return directory(for: kind).appendingPathComponent("\(code).ttpack", isDirectory: false)
        }
    }

    func vadModelURL() -> URL {
        directory(for: .tinyasr).appendingPathComponent("silero_vad.onnx", isDirectory: false)
    }

    func coreTranslateModelURL() -> URL {
        directory(for: .tinytranslate).appendingPathComponent("core.ttpack", isDirectory: false)
    }

    func remoteModelURL(for kind: TextModelKind, language: TextLanguage) -> URL {
        switch kind {
        case .tinyasr:
            let pack = Self.asrPackName(for: language)
            return URL(string: "https://huggingface.co/TelegramMessenger/TinyASR/resolve/main/models/\(pack).tzf.gz")!
        case .tinytranslate:
            let code = (language == .auto) ? "en" : language.rawValue
            return URL(string: "https://raw.githubusercontent.com/dkaraush/tinytranslate/main/models/\(code).ttpack.gz")!
        }
    }

    static func asrPackName(for language: TextLanguage) -> String {
        switch language {
        case .auto, .en, .ru, .uk:
            return "en-ru-uk"
        case .es, .it, .pt:
            return "en-es-it-pt"
        case .fr, .de:
            return "fr-de"
        case .zh:
            return "zh"
        case .ja:
            return "ja"
        case .ko:
            return "ko"
        }
    }

    func isInstalled(_ kind: TextModelKind) -> Bool {
        let dir = directory(for: kind)
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else {
            return false
        }
        let contents = (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? []
        return !contents.isEmpty
    }

    func isLanguageInstalled(_ kind: TextModelKind, language: TextLanguage) -> Bool {
        FileManager.default.fileExists(atPath: modelFileURL(for: kind, language: language).path)
    }

    func lidModelURL() -> URL {
        directory(for: .tinyasr).appendingPathComponent("tinylid.bin", isDirectory: false)
    }

    func ensureLIDAndVADIfNeeded(onProgress: @escaping @Sendable (Double) -> Void = { _ in }) async throws {
        let vadDest = vadModelURL()
        if !FileManager.default.fileExists(atPath: vadDest.path) {
            let vadURL = URL(string: "https://huggingface.co/TelegramMessenger/TinyASR/resolve/main/models/silero_vad.onnx.gz")!
            try await downloadAndDecompress(from: vadURL, to: vadDest, onProgress: { p in onProgress(p * 0.5) })
        }
        let lidDest = lidModelURL()
        if !FileManager.default.fileExists(atPath: lidDest.path) {
            let lidURL = URL(string: "https://huggingface.co/TelegramMessenger/TinyASR/resolve/main/models/tinylid.bin.gz")!
            try await downloadAndDecompress(from: lidURL, to: lidDest, onProgress: { p in onProgress(0.5 + p * 0.5) })
        }
        onProgress(1.0)
    }

    func ensureModel(
        for kind: TextModelKind,
        language: TextLanguage,
        onProgress: @escaping @Sendable (Double) -> Void
    ) async throws {
        if kind == .tinyasr {
            let vadDest = vadModelURL()
            if !FileManager.default.fileExists(atPath: vadDest.path) {
                let vadURL = URL(string: "https://huggingface.co/TelegramMessenger/TinyASR/resolve/main/models/silero_vad.onnx.gz")!
                try await downloadAndDecompress(from: vadURL, to: vadDest, onProgress: { p in onProgress(p * 0.15) })
            }
            let lidDest = directory(for: .tinyasr).appendingPathComponent("tinylid.bin", isDirectory: false)
            if !FileManager.default.fileExists(atPath: lidDest.path) {
                let lidURL = URL(string: "https://huggingface.co/TelegramMessenger/TinyASR/resolve/main/models/tinylid.bin.gz")!
                try await downloadAndDecompress(from: lidURL, to: lidDest, onProgress: { p in onProgress(0.15 + p * 0.15) })
            }
        } else if kind == .tinytranslate {
            let coreDest = coreTranslateModelURL()
            if !FileManager.default.fileExists(atPath: coreDest.path) {
                let coreURL = URL(string: "https://raw.githubusercontent.com/dkaraush/tinytranslate/main/models/core.ttpack.gz")!
                try await downloadAndDecompress(from: coreURL, to: coreDest, onProgress: { p in onProgress(p * 0.3) })
            }
            let code = (language == .auto) ? "en" : language.rawValue
            let base = "https://raw.githubusercontent.com/dkaraush/tinytranslate/main/models"
            let parts = [
                ("\(code).ttpack", "\(base)/\(code).ttpack.gz", 0.3, 0.25),
                ("\(code)_in.ttpack", "\(base)/\(code)_in.ttpack.gz", 0.55, 0.22),
                ("\(code)_out.ttpack", "\(base)/\(code)_out.ttpack.gz", 0.77, 0.23)
            ]
            for (filename, urlStr, start, span) in parts {
                let partDest = directory(for: .tinytranslate).appendingPathComponent(filename, isDirectory: false)
                if !FileManager.default.fileExists(atPath: partDest.path), let url = URL(string: urlStr) {
                    try await downloadAndDecompress(from: url, to: partDest, onProgress: { p in onProgress(start + p * span) })
                }
            }
            onProgress(1.0)
            return
        }

        let destination = modelFileURL(for: kind, language: language)
        if FileManager.default.fileExists(atPath: destination.path) {
            onProgress(1.0)
            return
        }
        let remoteURL = remoteModelURL(for: kind, language: language)
        try await downloadAndDecompress(from: remoteURL, to: destination, onProgress: onProgress)
    }

    private func downloadAndDecompress(
        from url: URL,
        to destination: URL,
        onProgress: @escaping @Sendable (Double) -> Void
    ) async throws {
        if url.pathExtension == "gz" {
            let gzTemp = destination.appendingPathExtension("gz")
            try await downloader.download(from: url, to: gzTemp, onProgress: onProgress)
            try Self.gunzipFile(at: gzTemp, to: destination)
            try? FileManager.default.removeItem(at: gzTemp)
        } else {
            try await downloader.download(from: url, to: destination, onProgress: onProgress)
        }
    }

    private static func gunzipFile(at source: URL, to destination: URL) throws {
        let data = try Data(contentsOf: source)
        // If downloader already returned raw/mock bytes (not gzip magic 1f 8b), write as-is.
        if data.count < 2 || data[0] != 0x1f || data[1] != 0x8b {
            try data.write(to: destination, options: .atomic)
            return
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/gunzip")
        process.arguments = ["-c", source.path]
        let outPipe = Pipe()
        process.standardOutput = outPipe
        try process.run()
        let decompressed = outPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0, !decompressed.isEmpty else {
            throw TextTabError.processFailed("Failed to decompress \(source.lastPathComponent)")
        }
        try decompressed.write(to: destination, options: .atomic)
    }

    func hasExecutableRuntime(_ kind: TextModelKind) -> Bool {
        let localBin = binaryPath(for: kind).path
        if FileManager.default.isExecutableFile(atPath: localBin) {
            return true
        }
        return Self.findInSystemPath(kind.rawValue) != nil
    }

    func resolvedExecutableURL(for kind: TextModelKind) -> URL? {
        if let resourceURL = Bundle.main.resourceURL {
            let bundled = resourceURL.appendingPathComponent(kind.rawValue, isDirectory: false)
            if FileManager.default.isExecutableFile(atPath: bundled.path) {
                return bundled
            }
        }
        let local = binaryPath(for: kind)
        if FileManager.default.isExecutableFile(atPath: local.path) {
            return local
        }
        if let systemPath = Self.findInSystemPath(kind.rawValue) {
            return URL(fileURLWithPath: systemPath)
        }
        return nil
    }

    func status(for kind: TextModelKind, language: TextLanguage? = nil) -> TextModelStatus {
        if let language {
            return isLanguageInstalled(kind, language: language) ? .ready : .notInstalled
        }
        return isInstalled(kind) ? .ready : .notInstalled
    }

    func ensureDirectories() throws {
        for kind in TextModelKind.allCases {
            try FileManager.default.createDirectory(at: directory(for: kind), withIntermediateDirectories: true)
        }
    }

    private static func findInSystemPath(_ executable: String) -> String? {
        let candidates = [
            "/opt/homebrew/bin/\(executable)",
            "/usr/local/bin/\(executable)"
        ]
        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            return path
        }
        return nil
    }
}
