import Foundation

@MainActor
protocol AudioCaptureProviding: AnyObject {
    var onLevelUpdate: ((Float) -> Void)? { get set }
    var isRecording: Bool { get }
    func requestPermission() async -> Bool
    func startRecording() throws
    func snapshot() -> [Float]
    func stopRecording() -> [Float]
}

protocol SpeechRecognitionEngine: Sendable {
    var isAvailable: Bool { get }
    func transcribe(samples: [Float], sampleRate: Double, language: TextLanguage) async throws -> String
}

protocol TextTranslationEngine: Sendable {
    var isAvailable: Bool { get }
    func translate(text: String, from source: TextLanguage, to target: TextLanguage) async throws -> String
}
