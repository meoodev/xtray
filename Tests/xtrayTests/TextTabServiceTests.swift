import XCTest
@testable import xtray

@MainActor
private final class MockAudioCapture: AudioCaptureProviding {
    var onLevelUpdate: ((Float) -> Void)?
    var isRecording = false
    var permissionGranted = true
    var recordedSamples: [Float] = [0.1, -0.2, 0.3, 0.0]
    var shouldThrowOnStart = false

    func requestPermission() async -> Bool {
        permissionGranted
    }

    func startRecording() throws {
        if shouldThrowOnStart {
            throw TextTabError.processFailed("Audio start failed")
        }
        isRecording = true
        onLevelUpdate?(0.5)
    }

    func snapshot() -> [Float] {
        recordedSamples
    }

    func stopRecording() -> [Float] {
        isRecording = false
        onLevelUpdate?(0)
        return recordedSamples
    }
}

private struct MockASREngine: SpeechRecognitionEngine {
    var isAvailable = true
    var result: Result<String, Error> = .success("Привет мир")

    func transcribe(samples: [Float], sampleRate: Double, language: TextLanguage) async throws -> String {
        switch result {
        case .success(let text): return text
        case .failure(let error): throw error
        }
    }
}

private struct MockTranslateEngine: TextTranslationEngine {
    var isAvailable = true
    var result: Result<String, Error> = .success("Hello world")

    func translate(text: String, from source: TextLanguage, to target: TextLanguage) async throws -> String {
        switch result {
        case .success(let translated): return translated
        case .failure(let error): throw error
        }
    }
}

@MainActor
final class TextTabServiceTests: XCTestCase {
    func testIslandTabIncludesTextTab() {
        XCTAssertTrue(IslandTab.allCases.contains(.text))
        XCTAssertEqual(IslandTab.text.localizationKey, .tabText)
        XCTAssertFalse(IslandTab.text.systemImage.isEmpty)
        XCTAssertEqual(L10n.string(for: .tabText, language: .en), "Text")
        XCTAssertEqual(L10n.string(for: .tabText, language: .ru), "Текст")
    }

    func testDictationFlowTranscribesAndAppendsText() async {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("xtray-text-tests-\(UUID().uuidString)")
        let manager = TextModelManager(baseDirectory: tempDir)
        let audio = MockAudioCapture()
        let asr = MockASREngine(result: .success("Привет мир"))
        let translator = MockTranslateEngine()
        let service = TextTabService(
            modelManager: manager,
            audioCapture: audio,
            asrEngine: asr,
            translateEngine: translator
        )

        await service.startDictation()
        XCTAssertTrue(service.isRecording)
        XCTAssertEqual(service.audioLevel, 0.5, accuracy: 0.001)

        await service.stopDictation()
        XCTAssertFalse(service.isRecording)
        XCTAssertFalse(service.isTranscribing)
        XCTAssertEqual(service.sourceText, "Привет мир")
        XCTAssertNil(service.errorMessage)
    }

    func testDictationPermissionDeniedSetsError() async {
        let audio = MockAudioCapture()
        audio.permissionGranted = false
        let service = TextTabService(audioCapture: audio, asrEngine: MockASREngine(), translateEngine: MockTranslateEngine())

        await service.startDictation()
        XCTAssertFalse(service.isRecording)
        XCTAssertEqual(service.errorMessage, TextTabError.microphonePermissionDenied.localizedDescription)
    }

    func testTranslateFlowAndSwapLanguages() async {
        let service = TextTabService(
            audioCapture: MockAudioCapture(),
            asrEngine: MockASREngine(),
            translateEngine: MockTranslateEngine(result: .success("Hello world"))
        )
        service.sourceLanguage = .ru
        service.targetLanguage = .en
        service.sourceText = "Привет мир"

        await service.translate()
        XCTAssertEqual(service.sourceText, "Привет мир")
        XCTAssertEqual(service.translatedText, "Hello world")
        XCTAssertTrue(service.isShowingTranslation)
        XCTAssertNil(service.errorMessage)

        await service.toggleTranslationView()
        XCTAssertFalse(service.isShowingTranslation)

        service.swapLanguages()
        XCTAssertEqual(service.sourceLanguage, .en)
        XCTAssertEqual(service.targetLanguage, .ru)
    }

    func testTranslateEmptyTextSetsError() async {
        let service = TextTabService(
            audioCapture: MockAudioCapture(),
            asrEngine: MockASREngine(),
            translateEngine: MockTranslateEngine()
        )
        service.sourceText = "   "
        await service.translate()
        XCTAssertEqual(service.errorMessage, TextTabError.emptyText.localizedDescription)
        XCTAssertTrue(service.translatedText.isEmpty)
    }

    func testClearResetsState() {
        let service = TextTabService(
            audioCapture: MockAudioCapture(),
            asrEngine: MockASREngine(),
            translateEngine: MockTranslateEngine()
        )
        service.sourceText = "test"
        service.translatedText = "тест"
        service.errorMessage = "err"
        XCTAssertTrue(service.canClear)

        service.clear()
        XCTAssertFalse(service.canClear)
        XCTAssertEqual(service.sourceText, "")
        XCTAssertEqual(service.translatedText, "")
        XCTAssertNil(service.errorMessage)
    }

    func testWAVWriterProducesValidHeaderAndPayload() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("xtray-wav-\(UUID().uuidString).wav")
        defer { try? FileManager.default.removeItem(at: url) }

        let samples: [Float] = [0.0, 0.5, -0.5, 1.0, -1.0]
        try TinyASRService.writeWAV(samples: samples, sampleRate: 16_000, to: url)

        let data = try Data(contentsOf: url)
        XCTAssertEqual(data.count, 44 + samples.count * 2)
        XCTAssertEqual(String(data: data[0..<4], encoding: .ascii), "RIFF")
        XCTAssertEqual(String(data: data[8..<12], encoding: .ascii), "WAVE")
        XCTAssertEqual(String(data: data[36..<40], encoding: .ascii), "data")
    }

    func testOnDemandModelDownloadDoesNotRunOnInitAndDownloadsPerLanguage() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("xtray-download-tests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }

        actor RecordingDownloader: ModelDownloading {
            var urls: [URL] = []
            func download(from url: URL, to destination: URL, onProgress: @escaping @Sendable (Double) -> Void) async throws {
                urls.append(url)
                onProgress(0.5)
                try FileManager.default.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data([0x01]).write(to: destination)
                onProgress(1.0)
            }
            func count() -> Int { urls.count }
            func isEmpty() -> Bool { urls.isEmpty }
        }

        let downloader = RecordingDownloader()
        let manager = TextModelManager(baseDirectory: tempDir, downloader: downloader)
        let service = TextTabService(
            modelManager: manager,
            audioCapture: MockAudioCapture(),
            asrEngine: MockASREngine(),
            translateEngine: MockTranslateEngine(result: .success("Bonjour"))
        )

        // Nothing downloaded on init
        let initiallyEmpty = await downloader.isEmpty()
        XCTAssertTrue(initiallyEmpty)
        XCTAssertFalse(manager.isLanguageInstalled(.tinyasr, language: .auto))
        XCTAssertFalse(manager.isLanguageInstalled(.tinytranslate, language: .fr))

        // Choosing target language and translating triggers on-demand download
        service.targetLanguage = .fr
        service.sourceText = "Hello"
        await service.translate()
        XCTAssertEqual(service.translatedText, "Bonjour")
        XCTAssertTrue(manager.isLanguageInstalled(.tinytranslate, language: .fr))
        XCTAssertEqual(service.translateStatus, .ready)
        let downloadCount = await downloader.count()
        XCTAssertEqual(downloadCount, 7) // core + target (fr) + detected source (en)
    }

    func testBinaryAloneWithoutModelPackReportsNotInstalled() throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("xtray-binonly-tests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let manager = TextModelManager(baseDirectory: tempDir)
        try manager.ensureDirectories()
        let asrBin = manager.binaryPath(for: .tinyasr)
        try Data("#!/bin/sh\n".utf8).write(to: asrBin)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: asrBin.path)

        let service = TextTabService(modelManager: manager, audioCapture: MockAudioCapture())
        XCTAssertEqual(service.asrStatus, .notInstalled)
        XCTAssertFalse(service.isASRAvailable)
        XCTAssertFalse(service.isTranslateAvailable)
    }
}
