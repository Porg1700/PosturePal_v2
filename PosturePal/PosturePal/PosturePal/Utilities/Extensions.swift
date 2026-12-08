import Foundation
import SwiftUI
import CoreMotion

// MARK: - Double Extensions
extension Double {
    func formatted(decimalPlaces: Int = 1) -> String {
        String(format: "%.\(decimalPlaces)f", self)
    }

    var degreesToRadians: Double {
        self * .pi / 180
    }

    var radiansToDegrees: Double {
        self * 180 / .pi
    }
}

// MARK: - CMAttitude Extensions
extension CMAttitude {
    var pitchDegrees: Double { pitch.radiansToDegrees }
    var rollDegrees: Double { roll.radiansToDegrees }
    var yawDegrees: Double { yaw.radiansToDegrees }

    func normalizedYaw() -> Double {
        var y = yawDegrees
        while y > 180 { y -= 360 }
        while y < -180 { y += 360 }
        return y
    }
}

// MARK: - View Extensions
extension View {
    func glassCard(cornerRadius: CGFloat = 20) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    }

    func pulseAnimation(_ isActive: Bool, scale: CGFloat = 1.05) -> some View {
        self
            .scaleEffect(isActive ? scale : 1.0)
            .animation(
                isActive ? .easeInOut(duration: 0.8).repeatForever(autoreverses: true) : .default,
                value: isActive
            )
    }
}

// MARK: - Color Extensions
extension Color {
    static let postureDarkBlue = Color(red: 0.05, green: 0.1, blue: 0.2)
    static let postureMidBlue = Color(red: 0.1, green: 0.2, blue: 0.35)
    static let postureLightBlue = Color(red: 0.15, green: 0.3, blue: 0.5)
    static let postureAccent = Color(red: 0.0, green: 0.7, blue: 1.0)
    static let postureAccentDim = Color(red: 0.0, green: 0.5, blue: 0.8)

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Date Extensions
extension Date {
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "nl_NL")
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - Array Extensions
extension Array where Element == Double {
    var average: Double {
        guard !isEmpty else { return 0 }
        return reduce(0, +) / Double(count)
    }
}