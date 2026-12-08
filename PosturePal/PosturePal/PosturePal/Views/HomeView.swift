import SwiftUI

struct HomeView: View {
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var settings: Settings
    @State private var showCalibration = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        // Status Header
                        StatusHeader()

                        // Posture Ring (Main Visual)
                        PostureRingView()
                            .frame(width: 280, height: 280)
                            .padding(.vertical, 8)

                        // Current Metrics
                        MetricsGrid()

                        // Quick Actions
                        QuickActions()

                        // Session Info (if monitoring)
                        if postureManager.isMonitoring, let start = postureManager.sessionStartDate {
                            SessionInfoCard(startDate: start)
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
                .refreshable {
                    // Pull to refresh - recheck connection
                    if !MotionManager.shared.isConnected {
                        // Connection will auto-reconnect
                    }
                }
            }
            .navigationTitle("PosturePal")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCalibration = true
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3)
                            .foregroundColor(.postureAccent)
                    }
                    .disabled(!settings.isCalibrated || !MotionManager.shared.isConnected)
                }
            }
            .sheet(isPresented: $showCalibration) {
                CalibrationView(isRecalibrating: true)
            }
        }
    }
}

// MARK: - Subviews
struct StatusHeader: View {
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var settings: Settings
    @EnvironmentObject var motionManager: MotionManager

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                // Connection Status
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(motionManager.isConnected ? Color.green : Color.red)
                            .frame(width: 10, height: 10)
                        Text(motionManager.isConnected ? "AirPods verbonden" : "AirPods niet gevonden")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.white)
                    }

                    if let error = motionManager.connectionError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer()

                // Monitoring Toggle
                Toggle("", isOn: Binding(
                    get: { postureManager.isMonitoring && settings.isMonitoringEnabled },
                    set: { newValue in
                        if newValue {
                            postureManager.startMonitoring()
                        } else {
                            postureManager.stopMonitoring()
                        }
                    }
                ))
                .toggleStyle(SwitchToggleStyle(tint: .postureAccent))
                .disabled(!settings.isCalibrated || !motionManager.isConnected)
            }
        }
    }
}

struct MetricsGrid: View {
    @EnvironmentObject var postureManager: PostureManager

    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            MetricCard(
                title: "Houding Score",
                value: "\(Int(postureManager.postureScore * 100))%",
                icon: "figure.stand",
                color: postureColor,
                trend: postureManager.isSlouching ? .down : .neutral
            )

            MetricCard(
                title: "Afwijking",
                value: "\(Int(abs(postureManager.deltaPitch)))°",
                icon: "angle",
                color: .postureAccent,
                trend: .neutral
            )

            MetricCard(
                title: "Herinneringen",
                value: "\(postureManager.sessionReminderCount)",
                icon: "bell.badge",
                color: .orange,
                trend: .neutral
            )

            MetricCard(
                title: "Sessie",
                value: sessionDuration,
                icon: "clock",
                color: .green,
                trend: .neutral
            )
        }
    }

    private var postureColor: Color {
        if postureManager.postureScore > 0.8 { return .green }
        if postureManager.postureScore > 0.5 { return .orange }
        return .red
    }

    private var sessionDuration: String {
        guard let start = postureManager.sessionStartDate else { return "—" }
        let interval = Date().timeIntervalSince(start)
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct QuickActions: View {
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var settings: Settings
    @EnvironmentObject var motionManager: MotionManager

    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                Text("Snelacties")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 16) {
                    // Test Alert Button
                    ActionButton(
                        title: "Test Piep",
                        icon: "speaker.wave.3",
                        color: .postureAccent,
                        disabled: !motionManager.isConnected
                    ) {
                        AlertSoundGenerator.shared.playTestBeep(volume: Float(settings.alertVolume))
                    }

                    // Recalibrate Button
                    ActionButton(
                        title: "Herkalibreer",
                        icon: "arrow.clockwise",
                        color: .orange,
                        disabled: !settings.isCalibrated || !motionManager.isConnected
                    ) {
                        // Handled by sheet in HomeView
                    }
                }
            }
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(disabled ? 0.2 : 0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(color.opacity(disabled ? 0.3 : 0.5), lineWidth: 1)
                    )
            )
            .foregroundColor(disabled ? .white.opacity(0.4) : .white)
        }
        .disabled(disabled)
        .buttonStyle(.plain)
    }
}

struct SessionInfoCard: View {
    let startDate: Date
    @EnvironmentObject var postureManager: PostureManager

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Actieve sessie", systemImage: "timer")
                    .font(.headline)
                    .foregroundColor(.white)

                HStack(spacing: 20) {
                    InfoItem(label: "Gestart", value: startDate.formatted(date: .omitted, time: .shortened))
                    InfoItem(label: "Duur", value: durationString)
                    InfoItem(label: "Gem. Score", value: "\(Int(averageScore * 100))%")
                }
            }
        }
    }

    private var durationString: String {
        let interval = Date().timeIntervalSince(startDate)
        let hours = Int(interval) / 3600
        let minutes = Int(interval) % 3600 / 60
        if hours > 0 { return "\(hours)u \(minutes)m" }
        return "\(minutes)m"
    }

    private var averageScore: Double {
        let scores = postureManager.sessionPostureScores
        return scores.isEmpty ? 1.0 : scores.reduce(0, +) / Double(scores.count)
    }
}

struct InfoItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.5))
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
        }
    }
}