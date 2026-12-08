import Foundation
import CoreMotion

struct CalibrationData: Codable, Equatable {
    let pitch: Double
    let roll: Double
    let yaw: Double
    let timestamp: Date

    init(pitch: Double, roll: Double, yaw: Double) {
        self.pitch = pitch
        self.roll = roll
        self.yaw = yaw
        self.timestamp = Date()
    }

    init(from attitude: CMAttitude) {
        // Convert to degrees for storage
        self.pitch = attitude.pitch * 180 / .pi
        self.roll = attitude.roll * 180 / .pi
        self.yaw = attitude.yaw * 180 / .pi
        self.timestamp = Date()
    }

    var attitude: CMAttitude {
        let attitude = CMAttitude()
        // We can't directly set CMAttitude, so we store the reference values
        // and compute deltas in PostureManager
        return attitude
    }

    // Compute difference from current attitude to calibration
    func delta(from current: CMAttitude) -> (pitch: Double, roll: Double, yaw: Double) {
        let currentPitch = current.pitch * 180 / .pi
        let currentRoll = current.roll * 180 / .pi
        let currentYaw = current.yaw * 180 / .pi

        return (
            pitch: currentPitch - pitch,
            roll: currentRoll - roll,
            yaw: currentYaw - yaw
        )
    }

    // Check if current posture is "slouching" (forward head posture)
    func isSlouching(current: CMAttitude, threshold: Double) -> Bool {
        let delta = delta(from: current)
        // Positive pitch delta = head tilted forward
        return delta.pitch > threshold
    }

    // Get posture score (0-1, where 1 is perfect)
    func postureScore(current: CMAttitude, maxThreshold: Double = 30) -> Double {
        let delta = delta(from: current)
        let pitchDeviation = abs(delta.pitch)
        let rollDeviation = abs(delta.roll)

        // Combine pitch and roll deviation
        let totalDeviation = sqrt(pitchDeviation * pitchDeviation + rollDeviation * rollDeviation)
        let score = max(0, 1 - (totalDeviation / maxThreshold))
        return score
    }
}