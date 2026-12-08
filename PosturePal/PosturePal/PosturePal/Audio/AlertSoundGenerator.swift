import Foundation
import AVFoundation

final class AlertSoundGenerator: ObservableObject {
    static let shared = AlertSoundGenerator()

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var audioFormat: AVAudioFormat?

    private init() {
        setupAudioEngine()
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let engine = audioEngine, let player = playerNode else { return }

        // Create format for 44.1kHz mono
        audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)

        engine.attach(player)
        if let format = audioFormat {
            engine.connect(player, to: engine.mainMixerNode, format: format)
        }

        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    /// Speel de irritante piep: 2kHz square wave, 200ms, 3x met pauze
    func playAlert(volume: Float = 0.8) {
        guard let engine = audioEngine,
              let player = playerNode,
              let format = audioFormat else { return }

        // Generate the alert buffer
        let buffer = generateAlertBuffer(format: format, volume: volume)

        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)

        if !player.isPlaying {
            player.play()
        }
    }

    private func generateAlertBuffer(format: AVAudioFormat, volume: Float) -> AVAudioPCMBuffer {
        let sampleRate = format.sampleRate
        let channels = Int(format.channelCount)

        // Pattern: 3 beeps of 200ms each, separated by 100ms silence
        let beepDuration: Double = 0.2      // 200ms
        let silenceDuration: Double = 0.1   // 100ms
        let beepCount = 3
        let frequency: Double = 2000        // 2kHz - annoying but memorable

        let totalDuration = (beepDuration + silenceDuration) * Double(beepCount) - silenceDuration
        let totalFrames = AVAudioFrameCount(totalDuration * sampleRate)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames) else {
            fatalError("Could not create audio buffer")
        }
        buffer.frameLength = totalFrames

        let frameCount = Int(totalFrames)
        let samplesPerBeep = Int(beepDuration * sampleRate)
        let samplesPerSilence = Int(silenceDuration * sampleRate)

        for channel in 0..<channels {
            guard let channelData = buffer.floatChannelData?[channel] else { continue }

            var frameIndex = 0
            for beep in 0..<beepCount {
                // Generate square wave for this beep
                for i in 0..<samplesPerBeep {
                    let t = Double(i) / sampleRate
                    // Square wave: sign of sine
                    let value = sin(2 * .pi * frequency * t) >= 0 ? 1.0 : -1.0
                    // Apply envelope to avoid clicks
                    let envelope = envelopeForSample(i, total: samplesPerBeep)
                    channelData[frameIndex] = Float(value * envelope * volume)
                    frameIndex += 1
                }

                // Silence between beeps (except after last)
                if beep < beepCount - 1 {
                    for i in 0..<samplesPerSilence {
                        channelData[frameIndex] = 0
                        frameIndex += 1
                    }
                }
            }
        }

        return buffer
    }

    /// Envelope to prevent clicking at start/end of beeps
    private func envelopeForSample(_ index: Int, total: Int) -> Double {
        let attackFrames = min(total / 10, 100)  // 10% attack, max 100 samples
        let releaseFrames = min(total / 10, 100)

        if index < attackFrames {
            return Double(index) / Double(attackFrames)  // Fade in
        } else if index >= total - releaseFrames {
            return Double(total - index) / Double(releaseFrames)  // Fade out
        }
        return 1.0
    }

    /// Test function - play a single beep for testing
    func playTestBeep(volume: Float = 0.5) {
        guard let engine = audioEngine,
              let player = playerNode,
              let format = audioFormat else { return }

        let sampleRate = format.sampleRate
        let duration = 0.15 // 150ms
        let frequency = 2000.0
        let frames = AVAudioFrameCount(duration * sampleRate)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return }
        buffer.frameLength = frames

        for channel in 0..<Int(format.channelCount) {
            guard let channelData = buffer.floatChannelData?[channel] else { continue }
            for i in 0..<Int(frames) {
                let t = Double(i) / sampleRate
                let value = sin(2 * .pi * frequency * t) >= 0 ? 1.0 : -1.0
                let envelope = envelopeForSample(i, total: Int(frames))
                channelData[i] = Float(value * envelope * volume)
            }
        }

        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }
}