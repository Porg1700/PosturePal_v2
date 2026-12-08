import SwiftUI

@main
struct PosturePalApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var postureManager = PostureManager.shared
    @StateObject private var settings = Settings.shared
    @StateObject private var backgroundAudio = BackgroundAudioManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(postureManager)
                .environmentObject(settings)
                .environmentObject(backgroundAudio)
                .preferredColorScheme(.dark)
                .onAppear {
                    // Start background audio keep-alive
                    backgroundAudio.start()
                    // Start motion monitoring if calibrated
                    if settings.isCalibrated {
                        postureManager.startMonitoring()
                    }
                }
                .onChange(of: settings.isMonitoringEnabled) { _, newValue in
                    if newValue && settings.isCalibrated {
                        postureManager.startMonitoring()
                    } else {
                        postureManager.stopMonitoring()
                    }
                }
                .onChange(of: settings.backgroundModeEnabled) { _, newValue in
                    backgroundAudio.setEnabled(newValue)
                }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var postureManager: PostureManager
    @EnvironmentObject var settings: Settings

    var body: some View {
        Group {
            if !settings.isCalibrated {
                CalibrationView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: settings.isCalibrated)
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            StatisticsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.line.uptrend.xyaxis")
                }

            SettingsView()
                .tabItem {
                    Label("Instellingen", systemImage: "gearshape.fill")
                }
        }
        .accentColor(Color("AccentColor"))
    }
}