import Foundation

struct PostureSession: Identifiable, Codable {
    let id: UUID
    let startDate: Date
    let endDate: Date
    let duration: TimeInterval
    let reminderCount: Int
    let averagePostureScore: Double
    let sensitivityUsed: SensitivityRaw

    init(startDate: Date, endDate: Date, reminderCount: Int, averagePostureScore: Double, sensitivity: Sensitivity) {
        self.id = UUID()
        self.startDate = startDate
        self.endDate = endDate
        self.duration = endDate.timeIntervalSince(startDate)
        self.reminderCount = reminderCount
        self.averagePostureScore = averagePostureScore
        self.sensitivityUsed = SensitivityRaw(rawValue: sensitivity.rawValue)!
    }

    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        if hours > 0 {
            return "\(hours)u \(minutes)m"
        }
        return "\(minutes)m"
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "nl_NL")
        return formatter.string(from: startDate)
    }
}

// Helper for Codable
enum SensitivityRaw: String, Codable {
    case low, medium, high
}