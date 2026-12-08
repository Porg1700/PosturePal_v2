import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var settings: Settings
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var motionManager: MotionManager
    @EnvironmentObject var backgroundAudio: BackgroundAudioManager
    @State private var showExportSheet = false
    @State private var exportCSV = ""
    @State private var showResetAlert = false
    @State private var showTestAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                Form {
                    // Houding Section
                    Section {
                        SettingRow(title: "Gevoeligheid", subtitle: sensitivityDescription, icon: "slider.horizontal.3") {
                            Picker("", selection: $settings.sensitivity) {
                                ForEach(Sensitivity.allCases) { s in
                                    Text(s.displayName).tag(s)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.postureAccent)
                        }

                        SettingRow(title: "Achtergrondmodus", subtitle: "Blijft monitoren met scherm uit", icon: "moon.fill") {
                            Toggle("", isOn: $settings.backgroundModeEnabled)
                                .toggleStyle(SwitchToggleStyle(tint: .postureAccent))
                                .onChange(of: settings.backgroundModeEnabled) { _, newValue in
                                    backgroundAudio.setEnabled(newValue)
                                }
                        }

                        SettingRow(title: "Trilling", subtitle: "Haptische feedback bij waarschuwing", icon: "iphone.gen3.radiowaves.left.and.right") {
                            Toggle("", isOn: $settings.hapticsEnabled)
                                .toggleStyle(SwitchToggleStyle(tint: .postureAccent))
                        }

                        SettingRow(title: "Piep Volume", subtitle: "Luidheid van de waarschuwingspiep", icon: "speaker.wave.3") {
                            Slider(value: $settings.alertVolume, in: 0.1...1.0) {
                                Text("Volume")
                            }
                            .tint(.postureAccent)
                            .frame(width: 150)
                        }
                    } header: {
                        Text("Houding & Waarschuwingen")
                            .foregroundColor(.white.opacity(0.6))
                    }

                    // Calibration Section
                    Section {
                        SettingRow(title: "Status", subtitle: calibrationStatusText, icon: "checkmark.circle") {
                            Text(settings.isCalibrated ? "Gekalibreerd" : "Niet gekalibreerd")
                                .font(.caption)
                                .foregroundColor(settings.isCalibrated ? .green : .orange)
                        }

                        if settings.isCalibrated {
                            SettingRow(title: "Herkalibreer", subtitle: "Stel neutrale houding opnieuw in", icon: "arrow.clockwise") {
                                NavigationLink(destination: CalibrationView(isRecalibrating: true)) {
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.4))
                                }
                            }

                            SettingRow(title: "Reset Kalibratie", subtitle: "Verwijder opgeslagen calibratie", icon: "trash") {
                                Button("Reset") {
                                    showResetAlert = true
                                }
                                .foregroundColor(.red)
                            }
                        } else {
                            SettingRow(title: "Start Kalibratie", subtitle: "Vereist voor eerste gebruik", icon: "play.circle") {
                                NavigationLink(destination: CalibrationView()) {
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.4))
                                }
                            }
                        }
                    } header: {
                        Text("Calibratie")
                            .foregroundColor(.white.opacity(0.6))
                    }

                    // Monitoring Section
                    Section {
                        SettingRow(title: "Monitoring", subtitle: "Automatisch starten bij app openen", icon: "play.fill") {
                            Toggle("", isOn: $settings.isMonitoringEnabled)
                                .toggleStyle(SwitchToggleStyle(tint: .postureAccent))
                        }

                        SettingRow(title: "AirPods Status", subtitle: connectionStatusText, icon: "airpodspro") {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(motionManager.isConnected ? Color.green : Color.red)
                                    .frame(width: 8, height: 8)
                                Text(motionManager.isConnected ? "Verbonden" : "Niet verbonden")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }

                        if let error = motionManager.connectionError {
                            SettingRow(title: "Fout", subtitle: error, icon: "exclamationmark.triangle") {
                                EmptyView()
                            }
                            .foregroundColor(.orange)
                        }
                    } header: {
                        Text("Monitoring")
                            .foregroundColor(.white.opacity(0.6))
                    }

                    // Data Section
                    Section {
                        SettingRow(title: "Sessies", subtitle: "\(settings.sessions.count) sessies opgeslagen", icon: "chart.bar") {
                            NavigationLink(destination: StatisticsView()) {
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.4))
                            }
                        }

                        SettingRow(title: "Exporteer Data", subtitle: "CSV bestand delen", icon: "square.and.arrow.up") {
                            Button("Exporteren") {
                                exportCSV = settings.exportCSV()
                                showExportSheet = true
                            }
                            .foregroundColor(.postureAccent)
                        }

                        SettingRow(title: "Wis Alle Data", subtitle: "Verwijder alle sessies & calibratie", icon: "trash") {
                            Button("Wissen") {
                                showResetAlert = true
                            }
                            .foregroundColor(.red)
                        }
                    } header: {
                        Text("Data")
                            .foregroundColor(.white.opacity(0.6))
                    }

                    // Test Section
                    Section {
                        SettingRow(title: "Test Piep", subtitle: "Hoor de waarschuwingspiep", icon: "speaker.wave.3") {
                            Button("Test") {
                                AlertSoundGenerator.shared.playTestBeep(volume: Float(settings.alertVolume))
                            }
                            .foregroundColor(.postureAccent)
                        }

                        SettingRow(title: "Test Trilling", subtitle: "Test haptische feedback", icon: "iphone.gen3.radiowaves.left.and.right") {
                            Button("Test") {
                                let impact = UIImpactFeedbackGenerator(style: .heavy)
                                impact.impactOccurred()
                            }
                            .foregroundColor(.postureAccent)
                        }
                    } header: {
                        Text("Testen")
                            .foregroundColor(.white.opacity(0.6))
                    }

                    // About Section
                    Section {
                        SettingRow(title: "Versie", subtitle: "1.0.0", icon: "info.circle") {
                            EmptyView()
                        }

                        SettingRow(title: "Privacy", subtitle: "Geen data verlaat je toestel", icon: "lock.shield") {
                            EmptyView()
                        }

                        Link(destination: URL(string: "https://github.com")!) {
                            SettingRow(title: "Broncode", subtitle: "Open source op GitHub", icon: "chevron.left.forwardslash.chevron.right") {
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.4))
                            }
                        }
                    } header: {
                        Text("Over")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
            .navigationTitle("Instellingen")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showExportSheet) {
                ShareSheet(activityItems: [exportCSV])
            }
            .alert("Resetten?", isPresented: $showResetAlert) {
                Button("Alles Wissen", role: .destructive) {
                    settings.resetCalibration()
                    settings.clearSessions()
                }
                Button("Alleen Sessies", role: .destructive) {
                    settings.clearSessions()
                }
                Button("Annuleren", role: .cancel) {}
            } message: {
                Text("Wat wil je wissen? Calibratie reset betekent dat je opnieuw moet kalibreren.")
            }
        }
    }

    // MARK: - Computed Properties
    private var sensitivityDescription: String {
        switch settings.sensitivity {
        case .low: return "10° – Voor lezen, telefoon"
        case .medium: return "15° – Standaard werk"
        case .high: return "20° – Streng training"
        }
    }

    private var calibrationStatusText: String {
        if settings.isCalibrated {
            return "Laatst: \(Date().timeAgo)"
        }
        return "Vereist voor monitoring"
    }

    private var connectionStatusText: String {
        if motionManager.isConnected {
            return "AirPods Pro/Max gedetecteerd"
        }
        return "Zet AirPods in je oren"
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Preview
#Preview {
    SettingsView()
        .environmentObject(Settings.shared)
        .environmentObject(PostureManager.shared)
        .environmentObject(MotionManager.shared)
        .environmentObject(BackgroundAudioManager.shared)
}