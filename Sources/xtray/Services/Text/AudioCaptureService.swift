import AVFoundation
import Foundation

private final class AudioBufferCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var samples: [Float] = []

    func reset() {
        lock.lock()
        samples.removeAll(keepingCapacity: true)
        lock.unlock()
    }

    func append(_ chunk: [Float]) {
        lock.lock()
        samples.append(contentsOf: chunk)
        lock.unlock()
    }

    func snapshot() -> [Float] {
        lock.lock()
        let out = samples
        lock.unlock()
        return out
    }

    func drain() -> [Float] {
        lock.lock()
        let out = samples
        samples.removeAll(keepingCapacity: false)
        lock.unlock()
        return out
    }
}

/// Captures microphone audio via `AVAudioEngine` and converts it to 16 kHz mono Float32 PCM for `tinyasr`.
@MainActor
final class AudioCaptureService: AudioCaptureProviding {
    nonisolated static let targetSampleRate: Double = 16_000

    var onLevelUpdate: ((Float) -> Void)?
    private(set) var isRecording = false

    private var engine: AVAudioEngine?
    private let collector = AudioBufferCollector()

    func requestPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .audio)
        case .denied, .restricted:
            return false
        @unknown default:
            return false
        }
    }

    func startRecording() throws {
        guard !isRecording else { return }

        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)

        guard let targetFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: Self.targetSampleRate,
            channels: 1,
            interleaved: false
        ) else {
            throw TextTabError.processFailed("Unable to create 16 kHz audio format.")
        }

        guard let converter = AVAudioConverter(from: inputFormat, to: targetFormat) else {
            throw TextTabError.processFailed("Unable to initialize audio converter.")
        }

        collector.reset()
        Self.installAudioTap(
            on: inputNode,
            inputFormat: inputFormat,
            targetFormat: targetFormat,
            converter: converter,
            collector: collector,
            onLevel: { [weak self] level in
                Task { @MainActor [weak self] in
                    self?.onLevelUpdate?(level)
                }
            }
        )

        engine.prepare()
        try engine.start()
        self.engine = engine
        self.isRecording = true
    }

    nonisolated private static func installAudioTap(
        on inputNode: AVAudioInputNode,
        inputFormat: AVAudioFormat,
        targetFormat: AVAudioFormat,
        converter: AVAudioConverter,
        collector: AudioBufferCollector,
        onLevel: @escaping @Sendable (Float) -> Void
    ) {
        let targetRate = targetSampleRate
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { buffer, _ in
            let ratio = targetRate / max(1, inputFormat.sampleRate)
            let frameCapacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 32
            guard let converted = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: frameCapacity) else {
                return
            }

            var error: NSError?
            var didSupplyInput = false
            let inputBlock: AVAudioConverterInputBlock = { _, outStatus in
                if didSupplyInput {
                    outStatus.pointee = .noDataNow
                    return nil
                }
                didSupplyInput = true
                outStatus.pointee = .haveData
                return buffer
            }

            let status = converter.convert(to: converted, error: &error, withInputFrom: inputBlock)
            guard status != .error, error == nil,
                  let channelData = converted.floatChannelData?[0] else {
                return
            }

            let count = Int(converted.frameLength)
            guard count > 0 else { return }

            let chunk = Array(UnsafeBufferPointer(start: channelData, count: count))
            collector.append(chunk)

            let sumSquares = chunk.reduce(Float(0)) { $0 + $1 * $1 }
            let rms = sqrt(sumSquares / Float(count))
            let normalized = min(1, max(0, rms * 6))
            onLevel(normalized)
        }
    }

    func snapshot() -> [Float] {
        guard isRecording else { return [] }
        return collector.snapshot()
    }

    func stopRecording() -> [Float] {
        guard isRecording else { return [] }
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        isRecording = false
        onLevelUpdate?(0)
        return collector.drain()
    }
}
