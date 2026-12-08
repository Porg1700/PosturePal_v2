import Foundation
import CoreMotion
import Combine

final class MotionManager: ObservableObject {
    static let shared = MotionManager()

    // MARK: - Published Properties
    @Published var headphoneAttitude: CMAttitude?
    @Published var isConnected: Bool = false
    @Published var connectionError: String?

    // MARK: - Private Properties
    private let motionManager = CMHeadphoneMotionManager()
    private let updateInterval: TimeInterval = 1.0 / 30.0 // 30 Hz
    private var cancellables = Set<AnyCancellable>()

    private init() {
        setupMotionManager()
    }

    private func setupMotionManager() {
        // Check if headphone motion is available
        guard CMHeadphoneMotionManager.isDeviceMotionAvailable() else {
            connectionError = "Headphone motion niet beschikbaar op dit apparaat"
            return
        }

        // Observe connection status
        NotificationCenter.default.publisher(for: .CMHeadphoneMotionManagerDidConnect)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isConnected = true
                self?.connectionError = nil
                self?.startUpdatesIfNeeded()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .CMHeadphoneMotionManagerDidDisconnect)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isConnected = false
                self?.headphoneAttitude = nil
            }
            .store(in: &cancellables)

        // Initial connection check
        isConnected = motionManager.isDeviceMotionActive
    }

    func startUpdates() {
        guard CMHeadphoneMotionManager.isDeviceMotionAvailable() else {
            connectionError = "AirPods Pro/Max vereist voor houding-metingen"
            return
        }

        guard !motionManager.isDeviceMotionActive else { return }

        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            if let error = error {
                self?.handleError(error)
                return
            }

            if let motion = motion {
                self?.headphoneAttitude = motion.attitude
            }
        }
    }

    func stopUpdates() {
        motionManager.stopDeviceMotionUpdates()
        headphoneAttitude = nil
    }

    private func startUpdatesIfNeeded() {
        if PostureManager.shared.isMonitoring {
            startUpdates()
        }
    }

    private func handleError(_ error: Error) {
        let nsError = error as NSError
        switch nsError.code {
        case CMErrorCode.notAuthorized.rawValue:
            connectionError = "Geen toestemming voor bewegingssensoren. Controleer Instellingen > Privacy > Beweging."
        case CMErrorCode.deviceNotSupported.rawValue:
            connectionError = "AirPods Pro/Max vereist. Gewone AirPods hebben geen bewegingssensoren."
        case CMErrorCode.managerNotActive.rawValue:
            connectionError = "Motion manager niet actief. Probeer opnieuw."
        default:
            connectionError = "Fout: \(error.localizedDescription)"
        }
        stopUpdates()
    }

    // For calibration - get current attitude
    func getCurrentAttitude() -> CMAttitude? {
        return headphoneAttitude
    }
}