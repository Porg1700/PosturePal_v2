import SwiftUI

struct CalibrationView: View {
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var settings: Settings
    @EnvironmentObject var motionManager: MotionManager
    @Environment(\.dismiss) var dismiss

    let isRecalibrating: Bool

    @State private var calibrationStep: CalibrationStep = .instruction
    @State private var countdown: Int = 3
    @State private var capturedAttitude: CMAttitude?
    @State private var showSuccess = false

    init(isRecalibrating: Bool = false) {
        self.isRecalibrating = isRecalibrating
    }

    enum CalibrationStep {
        case instruction
        case countdown
        case capturing
        case success
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                VStack(spacing: 32) {
                    Spacer()

                    // Icon & Title
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.postureAccent.opacity(0.2))
                                .frame(width: 120, height: 120)

                            Image(systemName: stepIcon)
                                .font(.system(size: 50, weight: .light))
                                .foregroundColor(.postureAccent)
                                .symbolEffect(.bounce, value: calibrationStep == .capturing)
                        }

                        VStack(spacing: 8) {
                            Text(stepTitle)
                                .font(.title.weight(.bold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)

                            Text(stepSubtitle)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                    }

                    Spacer()

                    // Step-specific content
                    switch calibrationStep {
                    case .instruction:
                        InstructionView(onStart: startCountdown)

                    case .countdown:
                        CountdownView(countdown: countdown)

                    case .capturing:
                        CapturingView()

                    case .success:
                        SuccessView(onDone: finishCalibration)
                    }

                    Spacer()
                    Spacer()
                }
                .padding(.horizontal, 24)
            }
            .navigationTitle(isRecalibrating ? "Herkalibreer" : "Kalibratie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if calibrationStep != .success && calibrationStep != .capturing {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Annuleren") {
                            dismiss()
                        }
                        .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
        }
        .onAppear {
            if isRecalibrating {
                calibrationStep = .instruction
            }
        }
    }

    // MARK: - Step Content

    struct InstructionView: View {
        let onStart: () -> Void

        var body: some View {
            VStack(spacing: 20) {
                GlassCard {
                    VStack(spacing: 16) {
                        Text("Hoe te kalibreren")
                            .font(.headline)
                            .foregroundColor(.white)

                        VStack(alignment: .leading, spacing: 12) {
                            CalibrationStepRow(
                                number: "1",
                                text: "Zit **volledig rechtop** – oren boven schouders"
                            )
                            CalibrationStepRow(
                                number: "2",
                                text: "Kin iets naar binnen, kijk recht vooruit"
                            )
                            CalibrationStepRow(
                                number: "3",
                                text: "AirPods **in je oren**, niet in het etui"
                            )
                            CalibrationStepRow(
                                number: "4",
                                text: "Blijf **stil zitten** tijdens de telling"
                            )
                        }
                    }
                }

                Button(action: onStart) {
                    Text("Start Kalibratie")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.postureAccent)
                        )
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
                .disabled(!motionManager.isConnected)
            }
        }
    }

    struct CalibrationStepRow: View {
        let number: String
        let text: String

        var body: some View {
            HStack(alignment: .top, spacing: 12) {
                Text(number)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.postureAccent)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color.postureAccent.opacity(0.2)))

                Text(text)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    struct CountdownView: View {
        let countdown: Int

        var body: some View {
            VStack(spacing: 24) {
                Text("\(countdown)")
                    .font(.system(size: 100, weight: .thin, design: .rounded))
                    .foregroundColor(.white)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3), value: countdown)

                Text("Blijf stil zitten...")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
            .frame(height: 150)
        }
    }

    struct CapturingView: View {
        var body: some View {
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 8)
                        .frame(width: 100, height: 100)

                    Circle()
                        .trim(from: 0, to: 1)
                        .stroke(Color.postureAccent, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: UUID())
                }

                Text("Meet neutrale houding...")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(height: 150)
        }
    }

    struct SuccessView: View {
        let onDone: () -> Void

        var body: some View {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80, weight: .light))
                    .foregroundColor(.green)
                    .symbolEffect(.bounce, value: UUID())

                Text("Kalibratie voltooid!")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)

                Text("Je neutrale houding is opgeslagen. PosturePal waarschuwt je nu als je in elkaar zakt.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                Button(action: onDone) {
                    Text("Klaar")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.green)
                        )
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
            }
            .frame(height: 250)
        }
    }

    // MARK: - Helpers
    private var stepIcon: String {
        switch calibrationStep {
        case .instruction: return "figure.stand.line.dotted.figure.stand"
        case .countdown: return "timer"
        case .capturing: return "waveform.badge.magnifyingglass"
        case .success: return "checkmark.circle.fill"
        }
    }

    private var stepTitle: String {
        switch calibrationStep {
        case .instruction: return isRecalibrating ? "Herkalibratie" : "Welkom bij PosturePal"
        case .countdown: return "Bereid je voor"
        case .capturing: return "Kalibratie bezig..."
        case .success: return "Gereed!"
        }
    }

    private var stepSubtitle: String {
        switch calibrationStep {
        case .instruction:
            return isRecalibrating
                ? "Zit rechtop en druk op start om je neutrale houding opnieuw in te stellen."
                : "Stel je neutrale houding in. PosturePal meet je hoofdpositie via je AirPods Pro."
        case .countdown: return "Ga rechtop zitten en blijf stil"
        case .capturing: return "Even geduld, we meten je basispositie"
        case .success: return "Je houding is gecalibreerd"
        }
    }

    // MARK: - Actions
    private func startCountdown() {
        calibrationStep = .countdown
        countdown = 3

        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if countdown > 1 {
                countdown -= 1
            } else {
                timer.invalidate()
                startCapture()
            }
        }
    }

    private func startCapture() {
        calibrationStep = .capturing

        // Capture after brief moment
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            captureCalibration()
        }
    }

    private func captureCalibration() {
        guard let attitude = motionManager.headphoneAttitude else {
            // Fallback - use zero if no data
            settings.saveCalibration(pitch: 0, roll: 0, yaw: 0)
            calibrationStep = .success
            return
        }

        let pitch = attitude.pitch * 180 / .pi
        let roll = attitude.roll * 180 / .pi
        let yaw = attitude.yaw * 180 / .pi

        settings.saveCalibration(pitch: pitch, roll: roll, yaw: yaw)
        calibrationStep = .success
    }

    private func finishCalibration() {
        if isRecalibrating {
            dismiss()
        } else {
            // First time - dismiss will be handled by ContentView switching to MainTabView
        }
    }
}

// Preview
#Preview {
    CalibrationView()
        .environmentObject(PostureManager.shared)
        .environmentObject(Settings.shared)
        .environmentObject(MotionManager.shared)
}