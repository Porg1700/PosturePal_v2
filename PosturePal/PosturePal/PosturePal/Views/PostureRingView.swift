import SwiftUI

struct PostureRingView: View {
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var settings: Settings

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 12)

            // Threshold indicator ring
            Circle()
                .trim(from: 0, to: thresholdProgress)
                .stroke(Color.postureAccent.opacity(0.3), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))

            // Posture score ring (main)
            Circle()
                .trim(from: 0, to: postureManager.postureScore)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: ringColors),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: postureManager.postureScore)

            // Slouching alert pulse
            if postureManager.isSlouching {
                Circle()
                    .stroke(Color.red, lineWidth: 4)
                    .scaleEffect(1.1)
                    .opacity(0.6)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: postureManager.isSlouching)
            }

            // Center content
            VStack(spacing: 8) {
                // Head icon with tilt
                ZStack {
                    Image(systemName: "headphones")
                        .font(.system(size: 60, weight: .light))
                        .foregroundColor(.white.opacity(0.3))

                    Image(systemName: "figure.stand")
                        .font(.system(size: 50, weight: .medium))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(-postureManager.deltaPitch * 0.5))
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: postureManager.deltaPitch)
                }

                // Score text
                VStack(spacing: 2) {
                    Text("\(Int(postureManager.postureScore * 100))%")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.4), value: postureManager.postureScore)

                    Text(postureStatusText)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                // Delta indicator
                if abs(postureManager.deltaPitch) > 1 || abs(postureManager.deltaRoll) > 1 {
                    HStack(spacing: 16) {
                        DeltaIndicator(
                            label: "Voor/Achter",
                            value: postureManager.deltaPitch,
                            threshold: settings.sensitivity.thresholdDegrees,
                            axis: .pitch
                        )
                        DeltaIndicator(
                            label: "Zijwaarts",
                            value: postureManager.deltaRoll,
                            threshold: 10,
                            axis: .roll
                        )
                    }
                    .padding(.top, 4)
                }
            }
        }
    }

    private var thresholdProgress: CGFloat {
        let threshold = settings.sensitivity.thresholdDegrees
        // Map threshold (10-20°) to 0-1 range for 30° max
        return min(CGFloat(threshold / 30.0), 1.0)
    }

    private var ringColors: [Color] {
        if postureManager.isSlouching {
            return [.red, .orange, .red]
        }
        if postureManager.postureScore > 0.8 {
            return [.green, .mint, .green]
        }
        if postureManager.postureScore > 0.5 {
            return [.orange, .yellow, .orange]
        }
        return [.red, .orange, .red]
    }

    private var postureStatusText: String {
        if postureManager.isSlouching {
            return "Zakt door – rechtop!"
        }
        if postureManager.postureScore > 0.9 {
            return "Perfecte houding"
        }
        if postureManager.postureScore > 0.7 {
            return "Goede houding"
        }
        if postureManager.postureScore > 0.4 {
            return "Let op houding"
        }
        return "Slecht houding"
    }
}

struct DeltaIndicator: View {
    let label: String
    let value: Double
    let threshold: Double
    let axis: Axis

    enum Axis { case pitch, roll }

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.5))

            HStack(spacing: 4) {
                Image(systemName: directionIcon)
                    .font(.caption)
                    .foregroundColor(indicatorColor)

                Text("\(Int(abs(value)))°")
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .foregroundColor(indicatorColor)
                    .contentTransition(.numericText())
            }
        }
    }

    private var directionIcon: String {
        if axis == .pitch {
            return value > 0 ? "arrow.up" : "arrow.down"
        } else {
            return value > 0 ? "arrow.right" : "arrow.left"
        }
    }

    private var indicatorColor: Color {
        let absValue = abs(value)
        if absValue > threshold {
            return .red
        }
        if absValue > threshold * 0.7 {
            return .orange
        }
        return .green
    }
}

// Preview
#Preview {
    PostureRingView()
        .environmentObject(PostureManager.shared)
        .environmentObject(Settings.shared)
        .frame(width: 300, height: 300)
        .background(Color.postureDarkBlue)
}