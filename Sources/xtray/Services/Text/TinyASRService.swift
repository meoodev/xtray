import Foundation

/// Local speech-to-text engine backed by `dkaraush/tinyasr`.
/// Writes captured 16 kHz mono PCM to a temporary WAV file and invokes the local `tinyasr` runtime.
struct TinyASRService: SpeechRecognitionEngine, Sendable {
    private let modelManager: TextModelManager

    init(modelManager: TextModelManager = TextModelManager()) {
        self.modelManager = modelManager
    }

    var isAvailable: Bool {
        modelManager.hasExecutableRuntime(.tinyasr) && modelManager.isLanguageInstalled(.tinyasr, language: .auto)
    }

    func transcribe(samples: [Float], sampleRate: Double, language: TextLanguage) async throws -> String {
        guard !samples.isEmpty else {
            throw TextTabError.emptyAudio
        }
        guard modelManager.isInstalled(.tinyasr) else {
            throw TextTabError.modelNotInstalled(.tinyasr)
        }
        guard let executable = modelManager.resolvedExecutableURL(for: .tinyasr) else {
            throw TextTabError.runtimeUnavailable(.tinyasr)
        }

        let wavURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("xtray-dictation-\(UUID().uuidString).wav")
        defer { try? FileManager.default.removeItem(at: wavURL) }

        try Self.writeWAV(samples: samples, sampleRate: Int(sampleRate), to: wavURL)

        let arguments = [
            "--model-dir", modelManager.directory(for: .tinyasr).path,
            "--input", wavURL.path,
            "--lang", language.rawValue
        ]

        return try await Self.runProcess(executable: executable, arguments: arguments)
    }

    /// Writes mono 16-bit PCM WAV data so any `tinyasr` CLI wrapper can consume it directly.
    static func writeWAV(samples: [Float], sampleRate: Int, to url: URL) throws {
        var pcm = Data(capacity: samples.count * 2)
        for sample in samples {
            let clamped = max(-1.0, min(1.0, sample))
            var int16 = Int16(clamped * Float(Int16.max)).littleEndian
            withUnsafeBytes(of: &int16) { pcm.append(contentsOf: $0) }
        }

        let byteRate = UInt32(sampleRate * 2)
        let dataSize = UInt32(pcm.count)
        let riffSize = UInt32(36 + pcm.count)

        var header = Data()
        header.append(contentsOf: "RIFF".utf8)
        header.append(littleEndian: riffSize)
        header.append(contentsOf: "WAVE".utf8)
        header.append(contentsOf: "fmt ".utf8)
        header.append(littleEndian: UInt32(16))      // PCM chunk size
        header.append(littleEndian: UInt16(1))       // PCM format
        header.append(littleEndian: UInt16(1))       // mono
        header.append(littleEndian: UInt32(sampleRate))
        header.append(littleEndian: byteRate)
        header.append(littleEndian: UInt16(2))       // block align
        header.append(littleEndian: UInt16(16))      // bits per sample
        header.append(contentsOf: "data".utf8)
        header.append(littleEndian: dataSize)

        var fileData = Data(capacity: header.count + pcm.count)
        fileData.append(header)
        fileData.append(pcm)
        try fileData.write(to: url, options: .atomic)
    }

    private static func runProcess(executable: URL, arguments: [String]) async throws -> String {
        try await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = executable
            process.arguments = arguments

            let stdout = Pipe()
            let stderr = Pipe()
            process.standardOutput = stdout
            process.standardError = stderr

            try process.run()
            process.waitUntilExit()

            let outputData = stdout.fileHandleForReading.readDataToEndOfFile()
            let errorData = stderr.fileHandleForReading.readDataToEndOfFile()
            let output = String(decoding: outputData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            let errText = String(decoding: errorData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)

            guard process.terminationStatus == 0 else {
                throw TextTabError.processFailed(errText.isEmpty ? "tinyasr exited with code \(process.terminationStatus)" : errText)
            }
            return output
        }.value
    }
}

private extension Data {
    mutating func append(littleEndian value: UInt32) {
        var le = value.littleEndian
        Swift.withUnsafeBytes(of: &le) { append(contentsOf: $0) }
    }

    mutating func append(littleEndian value: UInt16) {
        var le = value.littleEndian
        Swift.withUnsafeBytes(of: &le) { append(contentsOf: $0) }
    }
}
