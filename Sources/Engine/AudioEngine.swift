import Foundation

#if canImport(AVFoundation)
import AVFoundation

public final class AudioEngine {
    private let engine: AVAudioEngine
    private let sourceNode: AVAudioSourceNode
    private let sampleRate: Double
    private var activeVoices: [ImpactVoice] = []
    private var pendingVoices: [ImpactVoice] = []
    private let pendingLock = NSLock()

    public init() {
        self.engine = AVAudioEngine()
        let outputNode = engine.outputNode
        let format = outputNode.inputFormat(forBus: 0)
        self.sampleRate = format.sampleRate

        self.sourceNode = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            return self.render(frames: frameCount, audioBufferList: audioBufferList)
        }

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
        engine.prepare()
    }

    public func start() {
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            assertionFailure("AudioEngine failed to start: \(error)")
        }
    }

    public func triggerImpact(frequency: Double, amplitude: Double, decay: Double) {
        guard frequency > 0, amplitude > 0, decay > 0 else { return }
        let voice = ImpactVoice(frequency: frequency,
                                amplitude: min(amplitude, 1.0),
                                decayDuration: decay,
                                sampleRate: sampleRate)
        pendingLock.lock()
        pendingVoices.append(voice)
        pendingLock.unlock()
    }

    private func render(frames frameCount: AVAudioFrameCount,
                        audioBufferList: UnsafeMutablePointer<AudioBufferList>) -> OSStatus {
        if pendingLock.try() {
            if !pendingVoices.isEmpty {
                activeVoices.append(contentsOf: pendingVoices)
                pendingVoices.removeAll(keepingCapacity: true)
            }
            pendingLock.unlock()
        }

        let bufferPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
        var channelPointers: [UnsafeMutablePointer<Float>] = []
        channelPointers.reserveCapacity(bufferPointer.count)

        for buffer in bufferPointer {
            guard let data = buffer.mData?.assumingMemoryBound(to: Float.self) else {
                continue
            }
            data.update(repeating: 0, count: Int(frameCount))
            channelPointers.append(data)
        }

        guard !activeVoices.isEmpty else { return noErr }

        for frameIndex in 0..<Int(frameCount) {
            var mixedSample: Float = 0
            var index = 0
            while index < activeVoices.count {
                let sample = activeVoices[index].nextSample()
                mixedSample += sample
                if activeVoices[index].isActive {
                    index += 1
                } else {
                    activeVoices.remove(at: index)
                }
            }
            let clampedSample = max(min(mixedSample, 1.0), -1.0)
            for channelPointer in channelPointers {
                channelPointer[frameIndex] = clampedSample
            }
        }

        return noErr
    }
}

private struct ImpactVoice {
    private let angularFrequency: Double
    private var phase: Double = 0
    private var envelope: Double = 1
    private let decayFactor: Double
    private let amplitude: Double
    private let sampleRate: Double

    init(frequency: Double, amplitude: Double, decayDuration: Double, sampleRate: Double) {
        self.angularFrequency = 2 * Double.pi * frequency
        self.amplitude = amplitude
        self.sampleRate = sampleRate
        self.decayFactor = exp(-1.0 / max(decayDuration * sampleRate, 1))
    }

    var isActive: Bool {
        envelope > 0.0005
    }

    mutating func nextSample() -> Float {
        let value = sin(phase) * amplitude * envelope
        phase += angularFrequency / sampleRate
        if phase > Double.pi * 2 {
            phase -= Double.pi * 2
        }
        envelope *= decayFactor
        return Float(value)
    }
}

#else

public final class AudioEngine {
    public init() {}
    public func start() {}
    public func triggerImpact(frequency: Double, amplitude: Double, decay: Double) {}
}

#endif
