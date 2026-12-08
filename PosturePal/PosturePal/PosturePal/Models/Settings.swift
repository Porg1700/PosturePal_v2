import Foundation
import Combine
import SwiftUI

final class Settings: ObservableObject {
    static let shared = Settings()

    // MARK: - Keys
    private enum Keys {
        static let isCalibrated = "settings.isCalibrated"
        static let calibrationPitch = "settings.calibrationPitch"
        static let calibrationRoll = "settings.calibrationRoll"
        static let calibrationYaw = "settings.calibrationYaw"
        static let sensitivity = "settings.sensitivity"
        static let isMonitoringEnabled = "settings.isMonitoringEnabled"
        static let backgroundModeEnabled = "settings.backgroundModeEnabled"
        static let alertVolume = "settings.alertVolume"
        static let hapticsEnabled = "settings.hapticsEnabled"
        static let sessions = "settings.sessions"
    }

    // MARK: - Published Properties
    @Published var isCalibrated: Bool = false {
        didSet { UserDefaults.standard.set(isCalibrated, forKey: Keys.isCalibrated) }
    }

    @Published var calibrationPitch: Double = 0 {
        didSet { UserDefaults.standard.set(calibrationPitch, forKey: Keys.calibrationPitch) }
    }

    @Published var calibrationRoll: Double = 0 {
        didSet { UserDefaults.standard.set(calibrationRoll, forKey: Keys.calibrationRoll) }
    }

    @Published var calibrationYaw: Double = 0 {
        didSet { UserDefaults.standard.set(calibrationYaw, forKey: Keys.calibrationYaw) }
    }

    @Published var sensitivity: Sensitivity = .medium {
        didSet { UserDefaults.standard.set(sensitivity.rawValue, forKey: Keys.sensitivity) }
    }

    @Published var isMonitoringEnabled: Bool = true {
        didSet { UserDefaults.standard.set(isMonitoringEnabled, forKey: Keys.isMonitoringEnabled) }
    }

    @Published var backgroundModeEnabled: Bool = true {
        didSet { UserDefaults.standard.set(backgroundModeEnabled, forKey: Keys.backgroundModeEnabled) }
    }

    @Published var alertVolume: Double = 0.8 {
        didSet { UserDefaults.standard.set(alertVolume, forKey: Keys.alertVolume) }
    }

    @Published var hapticsEnabled: Bool = true {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }

    @Published private(set) var sessions: [PostureSession] = [] {
        didSet { saveSessions() }
    }

    // MARK: - Init
    private init() {
        load()
    }

    private func load() {
        isCalibrated = UserDefaults.standard.bool(forKey: Keys.isCalibrated)
        calibrationPitch = UserDefaults.standard.double(forKey: Keys.calibrationPitch)
        calibrationRoll = UserDefaults.standard.double(forKey: Keys.calibrationRoll)
        calibrationYaw = UserDefaults.standard.double(forKey: Keys.calibrationYaw)

        if let raw = UserDefaults.standard.string(forKey: Keys.sensitivity),
           let sens = Sensitivity(rawValue: raw) {
            sensitivity = sens
        }

        isMonitoringEnabled = UserDefaults.standard.object(forKey: Keys.isMonitoringEnabled) as? Bool ?? true
        backgroundModeEnabled = UserDefaults.standard.object(forKey: Keys.backgroundModeEnabled) as? Bool ?? true
        alertVolume = UserDefaults.standard.double(forKey: Keys.alertVolume) == 0 ? 0.8 : UserDefaults.standard.double(forKey: Keys.alertVolume)
        hapticsEnabled = UserDefaults.standard.object(forKey: Keys.hapticsEnabled) as? Bool ?? true

        loadSessions()
    }

    // MARK: - Calibration
    func saveCalibration(pitch: Double, roll: Double, yaw: Double) {
        calibrationPitch = pitch
        calibrationRoll = roll
        calibrationYaw = yaw
        isCalibrated = true
    }

    func resetCalibration() {
        calibrationPitch = 0
        calibrationRoll = 0
        calibrationYaw = 0
        isCalibrated = false
    }

    // MARK: - Sessions
    func addSession(_ session: PostureSession) {
        sessions.insert(session, at: 0)
        if sessions.count > 100 {
            sessions = Array(sessions.prefix(100))
        }
    }

    func clearSessions() {
        sessions = []
    }

    private func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: Keys.sessions)
        }
    }

    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: Keys.sessions),
           let decoded = try? JSONDecoder().decode([PostureSession].self, from: data) {
            sessions = decoded
        }
    }

    // MARK: - Export
    func exportCSV() -> String {
        var csv = "Datum,Tijd (min),Herinneringen,Houding Score\n"
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "nl_NL")

        for session in sessions {
            let dateStr = formatter.string(from: session.startDate)
            let minutes = Int(session.duration / 60)
            csv += "\(dateStr),\(minutes),\(session.reminderCount),\(String(format: "%.0f", session.postureScore * 100))\n"
        }
        return csv
    }
}

// MARK: - Sensitivity Enum
enum Sensitivity: String, CaseIterable, Identifiable {
    case low = "low"
    case medium = "medium"
    case high = "high"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .low: return "Laag (10°)"
        case .medium: return "Middel (15°)"
        case .high: return "Hoog (20°)"
        }
    }

    var thresholdDegrees: Double {
        switch self {
        case .low: return 10
        case .medium: return 15
        case .high: return 20
        }
    }

    var description: String {
        switch self {
        case .low: return "Voor lezen, telefoon, ontspannen"
        case .medium: return "Standaard voor werk achter bureau"
        case .high: return "Streng, voor houdingstraining"
        }
    }

    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}