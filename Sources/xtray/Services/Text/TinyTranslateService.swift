import Foundation
import NaturalLanguage

/// Local text translation engine backed by `dkaraush/tinytranslate`.
struct TinyTranslateService: TextTranslationEngine, Sendable {
    private let modelManager: TextModelManager

    init(modelManager: TextModelManager = TextModelManager()) {
        self.modelManager = modelManager
    }

    var isAvailable: Bool {
        modelManager.hasExecutableRuntime(.tinytranslate) && modelManager.isLanguageInstalled(.tinytranslate, language: .en)
    }

    func translate(text: String, from source: TextLanguage, to target: TextLanguage) async throws -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw TextTabError.emptyText
        }
        guard let executable = modelManager.resolvedExecutableURL(for: .tinytranslate) else {
            throw TextTabError.runtimeUnavailable(.tinytranslate)
        }

        let resolvedSource = (source == .auto) ? Self.detectLanguage(for: trimmed) : source
        guard modelManager.isLanguageInstalled(.tinytranslate, language: resolvedSource) else {
            throw TextTabError.modelNotInstalled(.tinytranslate)
        }
        guard modelManager.isLanguageInstalled(.tinytranslate, language: target) else {
            throw TextTabError.modelNotInstalled(.tinytranslate)
        }

        let arguments = [
            "--model-dir", modelManager.directory(for: .tinytranslate).path,
            "--from", resolvedSource.rawValue,
            "--to", target.rawValue
        ]

        return try await Self.runProcess(executable: executable, arguments: arguments, stdinText: trimmed)
    }

    private static func detectLanguage(for text: String) -> TextLanguage {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        if let dominant = recognizer.dominantLanguage {
            let code = dominant.rawValue.prefix(2).lowercased()
            if let match = TextLanguage(rawValue: code), match != .auto {
                return match
            }
        }
        return .en
    }

    private static func runProcess(executable: URL, arguments: [String], stdinText: String) async throws -> String {
        try await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = executable
            process.arguments = arguments

            let stdin = Pipe()
            let stdout = Pipe()
            let stderr = Pipe()
            process.standardInput = stdin
            process.standardOutput = stdout
            process.standardError = stderr

            try process.run()
            if let data = stdinText.data(using: .utf8) {
                stdin.fileHandleForWriting.write(data)
            }
            try? stdin.fileHandleForWriting.close()
            process.waitUntilExit()

            let outputData = stdout.fileHandleForReading.readDataToEndOfFile()
            let errorData = stderr.fileHandleForReading.readDataToEndOfFile()
            let output = String(decoding: outputData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            let errText = String(decoding: errorData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)

            guard process.terminationStatus == 0 else {
                throw TextTabError.processFailed(errText.isEmpty ? "tinytranslate exited with code \(process.terminationStatus)" : errText)
            }
            return output
        }.value
    }
}
