import Foundation
import AVFoundation
import Combine

final class BackgroundAudioManager: ObservableObject {
    static let shared = BackgroundAudioManager()

    @Published var isEnabled: Bool = false

    private var audioPlayer: AVAudioPlayer?
    private var silenceTimer: Timer?

    private init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .allowBluetooth])
            try session.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    func start() {
        guard isEnabled else { return }
        playSilence()
    }

    func stop() {
        silenceTimer?.invalidate()
        silenceTimer = nil
        audioPlayer?.stop()
        audioPlayer = nil
    }

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        if enabled {
            start()
        } else {
            stop()
        }
    }

    private func playSilence() {
        // Create 1 second of silence
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        let frameCount = AVAudioFrameCount(format.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        // Fill with silence (zeros)
        if let channelData = buffer.floatChannelData?[0] {
            memset(channelData, 0, Int(frameCount) * MemoryLayout<Float>.size)
        }

        do {
            audioPlayer = try AVAudioPlayer(data: bufferToData(buffer)!)
            audioPlayer?.numberOfLoops = -1 // Infinite loop
            audioPlayer?.volume = 0.0001 // Near silent but keeps audio session alive
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()

            // Restart every 30 minutes to prevent iOS from killing it
            silenceTimer?.invalidate()
            silenceTimer = Timer.scheduledTimer(withTimeInterval: 30 * 60, repeats: true) { [weak self] _ in
                self?.restartSilence()
            }
        } catch {
            print("Failed to play silence: \(error)")
        }
    }

    private func restartSilence() {
        audioPlayer?.stop()
        playSilence()
    }

    private func bufferToData(_ buffer: AVAudioPCMBuffer) -> Data? {
        let format = buffer.format
        let frameLength = buffer.frameLength
        let channels = Int(format.channelCount)
        let bytesPerFrame = format.streamDescription.pointee.mBytesPerFrame
        let totalBytes = Int(frameLength) * Int(bytesPerFrame)

        var data = Data(count: totalBytes)
        data.withUnsafeMutableBytes { rawBufferPointer in
            for channel in 0..<channels {
                if let channelData = buffer.floatChannelData?[channel] {
                    let channelBytes = UnsafeRawBufferPointer(start: channelData, count: Int(frameLength) * MemoryLayout<Float>.size)
                    let destOffset = channel * Int(frameLength) * MemoryLayout<Float>.size
                    rawBufferPointer[destOffset..<destOffset + channelBytes.count].copyBytes(from: channelBytes)
                }
            }
        }
        return data
    }
}