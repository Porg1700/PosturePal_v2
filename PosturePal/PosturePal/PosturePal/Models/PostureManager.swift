import Foundation
import CoreMotion
import Combine
import AVFoundation

final class PostureManager: ObservableObject {
    static let shared = PostureManager()

    // MARK: - Published Properties
    @Published var currentPitch: Double = 0
    @Published var currentRoll: Double = 0
    @Published var currentYaw: Double = 0
    @Published var deltaPitch: Double = 0
    @Published var deltaRoll: Double = 0
    @Published var deltaYaw: Double = 0
    @Published var postureScore: Double = 1.0
    @Published var isSlouching: Bool = false
    @Published var isMonitoring: Bool = false
    @Published var lastAlertDate: Date?
    @Published var sessionReminderCount: Int = 0
    @Published var sessionStartDate: Date?
    @Published var sessionPostureScores: [Double] = []

    // MARK: - Private Properties
    private let motionManager = MotionManager.shared
    private let settings = Settings.shared
    private let alertSound = AlertSoundGenerator.shared
    private var cancellables = Set<AnyCancellable>()
    private var sessionTimer: Timer?
    private var alertCooldown: Timer?

    private init() {
        setupBindings()
    }

    private func setupBindings() {
        // Subscribe to motion updates
        motionManager.$headphoneAttitude
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] attitude in
                self?.processAttitude(attitude)
            }
            .store(in: &cancellables)

        // Subscribe to connection status
        motionManager.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                if !connected {
                    self?.handleDisconnection()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    func startMonitoring() {
        guard settings.isCalibrated else { return }
        guard motionManager.isConnected else {
            print("AirPods not connected")
            return
        }

        isMonitoring = true
        sessionStartDate = Date()
        sessionReminderCount = 0
        sessionPostureScores = []

        motionManager.startUpdates()
        startSessionTimer()
    }

    func stopMonitoring() {
        isMonitoring = false
        motionManager.stopUpdates()
        sessionTimer?.invalidate()
        sessionTimer = nil
        alertCooldown?.invalidate()
        alertCooldown = nil

        // Save session if it was long enough
        if let start = sessionStartDate, Date().timeIntervalSince(start) > 60 {
            saveSession()
        }
        sessionStartDate = nil
    }

    func refreshBackgroundMonitoring() {
        // Called from background task
        if isMonitoring && settings.backgroundModeEnabled {
            motionManager.startUpdates()
        }
    }

    // MARK: - Private Methods
    private func processAttitude(_ attitude: CMAttitude) {
        guard settings.isCalibrated else { return }

        // Current values in degrees
        currentPitch = attitude.pitch * 180 / .pi
        currentRoll = attitude.roll * 180 / .pi
        currentYaw = attitude.yaw * 180 / .pi

        // Calculate delta from calibration
        deltaPitch = currentPitch - settings.calibrationPitch
        deltaRoll = currentRoll - settings.calibrationRoll
        deltaYaw = currentYaw - settings.calibrationYaw

        // Normalize yaw delta to -180...180
        if deltaYaw > 180 { deltaYaw -= 360 }
        if deltaYaw < -180 { deltaYaw += 360 }

        // Calculate posture score
        let pitchDeviation = abs(deltaPitch)
        let rollDeviation = abs(deltaRoll)
        let totalDeviation = sqrt(pitchDeviation * pitchDeviation + rollDeviation * rollDeviation)
        postureScore = max(0, 1 - (totalDeviation / 30)) // 30° max deviation

        sessionPostureScores.append(postureScore)

        // Check for slouching (forward head posture)
        let threshold = settings.sensitivity.thresholdDegrees
        let wasSlouching = isSlouching
        isSlouching = deltaPitch > threshold

        // Trigger alert on transition to slouching
        if isSlouching && !wasSlouching && alertCooldown == nil {
            triggerAlert()
        }

        // Reset slouching after cooldown
        if wasSlouching && !isSlouching {
            alertCooldown?.invalidate()
            alertCooldown = nil
        }
    }

    private func triggerAlert() {
        // Play custom alert sound
        alertSound.playAlert(volume: Float(settings.alertVolume))

        // Haptic feedback
        if settings.hapticsEnabled {
            let impact = UIImpactFeedbackGenerator(style: .heavy)
            impact.impactOccurred()
        }

        sessionReminderCount += 1
        lastAlertDate = Date()

        // Cooldown: prevent repeated alerts for 3 seconds
        alertCooldown = Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { [weak self] _ in
            self?.alertCooldown = nil
        }
    }

    private func handleDisconnection() {
        // AirPods disconnected - pause monitoring
        if isMonitoring {
            stopMonitoring()
        }
    }

    private func startSessionTimer() {
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            // Session timer tick - could be used for live duration display
        }
    }

    private func saveSession() {
        guard let start = sessionStartDate else { return }

        let avgScore = sessionPostureScores.isEmpty ? 1.0 :
            sessionPostureScores.reduce(0, +) / Double(sessionPostureScores.count)

        let session = PostureSession(
            startDate: start,
            endDate: Date(),
            reminderCount: sessionReminderCount,
            averagePostureScore: avgScore,
            sensitivity: settings.sensitivity
        )

        settings.addSession(session)
    }
}