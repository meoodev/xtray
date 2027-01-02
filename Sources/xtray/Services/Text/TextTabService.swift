import AppKit
import Foundation

@MainActor
final class TextTabService: ObservableObject {
    @Published var sourceText: String = ""
    @Published var translatedText: String = ""
    @Published var isShowingTranslation: Bool = false
    @Published var sourceLanguage: TextLanguage = .auto {
        didSet { refreshModelStatus() }
    }
    @Published var targetLanguage: TextLanguage = .en {
        didSet { refreshModelStatus() }
    }
    @Published var isRecording: Bool = false
    @Published var isTranscribing: Bool = false
    @Published var isTranslating: Bool = false
    @Published var audioLevel: Float = 0
    @Published var errorMessage: String?
    @Published var copiedTranslation: Bool = false
    @Published var asrStatus: TextModelStatus = .notInstalled
    @Published var translateStatus: TextModelStatus = .notInstalled

    let modelManager: TextModelManager
    private let audioCapture: AudioCaptureProviding
    private let asrEngine: SpeechRecognitionEngine
    private let translateEngine: TextTranslationEngine
    private var activeTask: Task<Void, Never>?
    private var liveTranscriptionTask: Task<Void, Never>?
    private var dictationBaseText: String = ""

    init(
        modelManager: TextModelManager = TextModelManager(),
        audioCapture: AudioCaptureProviding? = nil,
        asrEngine: SpeechRecognitionEngine? = nil,
        translateEngine: TextTranslationEngine? = nil
    ) {
        self.modelManager = modelManager
        self.audioCapture = audioCapture ?? AudioCaptureService()
        self.asrEngine = asrEngine ?? TinyASRService(modelManager: modelManager)
        self.translateEngine = translateEngine ?? TinyTranslateService(modelManager: modelManager)
        self.asrStatus = modelManager.status(for: .tinyasr, language: .auto)
        self.translateStatus = modelManager.status(for: .tinytranslate, language: .en)

        self.audioCapture.onLevelUpdate = { [weak self] level in
            self?.audioLevel = level
        }
    }

    var canClear: Bool {
        !sourceText.isEmpty || !translatedText.isEmpty || errorMessage != nil
    }

    var isASRAvailable: Bool {
        asrEngine.isAvailable
    }

    var isTranslateAvailable: Bool {
        translateEngine.isAvailable
    }

    func refreshModelStatus() {
        asrStatus = modelManager.status(for: .tinyasr, language: sourceLanguage)
        translateStatus = modelManager.status(for: .tinytranslate, language: targetLanguage)
    }

    func ensureLIDReady() async {
        try? await modelManager.ensureLIDAndVADIfNeeded()
    }

    func ensureASRModelIfNeeded() async throws {
        guard !modelManager.isLanguageInstalled(.tinyasr, language: sourceLanguage) else {
            asrStatus = .ready
            return
        }
        asrStatus = .downloading(progress: 0)
        do {
            try await modelManager.ensureModel(for: .tinyasr, language: sourceLanguage) { [weak self] progress in
                Task { @MainActor [weak self] in
                    self?.asrStatus = .downloading(progress: progress)
                }
            }
            asrStatus = .ready
        } catch {
            asrStatus = .failed(error.localizedDescription)
            throw error
        }
    }

    func ensureTranslateModelIfNeeded() async throws {
        guard !modelManager.isLanguageInstalled(.tinytranslate, language: targetLanguage) else {
            translateStatus = .ready
            return
        }
        translateStatus = .downloading(progress: 0)
        do {
            try await modelManager.ensureModel(for: .tinytranslate, language: targetLanguage) { [weak self] progress in
                Task { @MainActor [weak self] in
                    self?.translateStatus = .downloading(progress: progress)
                }
            }
            translateStatus = .ready
        } catch {
            translateStatus = .failed(error.localizedDescription)
            throw error
        }
    }

    func toggleDictation() {
        if isTranscribing {
            cancelActiveOperation()
        } else if isRecording {
            liveTranscriptionTask?.cancel()
            liveTranscriptionTask = nil
            let samples = audioCapture.stopRecording()
            isRecording = false
            audioLevel = 0
            activeTask?.cancel()
            activeTask = Task { [weak self] in
                await self?.transcribeCapturedSamples(samples, replaceDictationChunk: true)
            }
        } else {
            activeTask?.cancel()
            activeTask = Task { [weak self] in
                await self?.startDictation()
            }
        }
    }

    func cancelActiveOperation() {
        liveTranscriptionTask?.cancel()
        liveTranscriptionTask = nil
        activeTask?.cancel()
        activeTask = nil
        if isRecording {
            _ = audioCapture.stopRecording()
            isRecording = false
        }
        isTranscribing = false
        isTranslating = false
        audioLevel = 0
        refreshModelStatus()
    }

    func startDictation() async {
        guard !isRecording && !isTranscribing else { return }
        errorMessage = nil

        let granted = await audioCapture.requestPermission()
        guard granted else {
            errorMessage = TextTabError.microphonePermissionDenied.localizedDescription
            return
        }

        do {
            try audioCapture.startRecording()
            isRecording = true
            dictationBaseText = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
            startLiveTranscriptionLoop()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func startLiveTranscriptionLoop() {
        liveTranscriptionTask?.cancel()
        liveTranscriptionTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(1000))
                guard !Task.isCancelled, let self, self.isRecording else { break }
                let samples = self.audioCapture.snapshot()
                // Need at least ~0.5s of 16 kHz audio for meaningful recognition.
                guard samples.count >= 8_000 else { continue }
                guard let text = try? await self.asrEngine.transcribe(
                    samples: samples,
                    sampleRate: AudioCaptureService.targetSampleRate,
                    language: self.sourceLanguage
                ) else { continue }
                guard !Task.isCancelled, self.isRecording else { break }
                self.applyDictatedText(text, replaceBase: true)
                if self.isShowingTranslation {
                    let liveSource = self.sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !liveSource.isEmpty,
                       let liveTranslated = try? await self.translateEngine.translate(
                           text: liveSource,
                           from: self.sourceLanguage,
                           to: self.targetLanguage
                       ),
                       !Task.isCancelled, self.isRecording, self.isShowingTranslation {
                        self.translatedText = liveTranslated
                    }
                }
            }
        }
    }

    private func applyDictatedText(_ raw: String, replaceBase: Bool) {
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        if replaceBase {
            sourceText = dictationBaseText.isEmpty ? cleaned : "\(dictationBaseText) \(cleaned)"
        } else if sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            sourceText = cleaned
        } else {
            sourceText += " " + cleaned
        }
    }

    func stopDictation() async {
        guard isRecording else { return }
        liveTranscriptionTask?.cancel()
        liveTranscriptionTask = nil
        let samples = audioCapture.stopRecording()
        isRecording = false
        audioLevel = 0
        await transcribeCapturedSamples(samples, replaceDictationChunk: true)
    }

    private func transcribeCapturedSamples(_ samples: [Float], replaceDictationChunk: Bool = false) async {
        guard !samples.isEmpty else {
            errorMessage = TextTabError.emptyAudio.localizedDescription
            return
        }

        isTranscribing = true
        errorMessage = nil
        defer { isTranscribing = false }

        do {
            if !asrEngine.isAvailable && !modelManager.isLanguageInstalled(.tinyasr, language: sourceLanguage) {
                try await ensureASRModelIfNeeded()
            }
            try Task.checkCancellation()
            let text = try await asrEngine.transcribe(
                samples: samples,
                sampleRate: AudioCaptureService.targetSampleRate,
                language: sourceLanguage
            )
            try Task.checkCancellation()
            applyDictatedText(text, replaceBase: replaceDictationChunk)
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleTranslationView() async {
        if isShowingTranslation {
            isShowingTranslation = false
        } else {
            await translate()
        }
    }

    func translate() async {
        let trimmed = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = TextTabError.emptyText.localizedDescription
            return
        }
        guard !isTranslating else { return }

        isTranslating = true
        errorMessage = nil
        defer { isTranslating = false }

        do {
            if !modelManager.isLanguageInstalled(.tinytranslate, language: targetLanguage) {
                try await ensureTranslateModelIfNeeded()
            }
            let effectiveSource = (sourceLanguage == .auto) ? TinyTranslateService.detectLanguage(for: trimmed) : sourceLanguage
            if !modelManager.isLanguageInstalled(.tinytranslate, language: effectiveSource) {
                translateStatus = .downloading(progress: 0)
                try await modelManager.ensureModel(for: .tinytranslate, language: effectiveSource) { [weak self] progress in
                    Task { @MainActor [weak self] in
                        self?.translateStatus = .downloading(progress: progress)
                    }
                }
                translateStatus = .ready
            }
            let result = try await translateEngine.translate(
                text: trimmed,
                from: effectiveSource,
                to: targetLanguage
            )
            translatedText = result
            isShowingTranslation = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func swapLanguages() {
        let previousTarget = targetLanguage
        if sourceLanguage != .auto {
            targetLanguage = sourceLanguage
            sourceLanguage = previousTarget
        } else {
            // When source is Auto, flip target between EN and RU for quick toggling.
            targetLanguage = (previousTarget == .en) ? .ru : .en
        }
        if !translatedText.isEmpty {
            let oldSource = sourceText
            sourceText = translatedText
            translatedText = oldSource
        }
    }

    func clear() {
        sourceText = ""
        translatedText = ""
        isShowingTranslation = false
        errorMessage = nil
        copiedTranslation = false
    }

    func copyTranslation() {
        let text = translatedText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        copiedTranslation = true
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(1.2))
            self?.copiedTranslation = false
        }
    }
}
