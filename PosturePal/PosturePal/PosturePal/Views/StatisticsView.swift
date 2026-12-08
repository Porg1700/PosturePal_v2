import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject var settings: Settings
    @State private var selectedPeriod: Period = .week

    enum Period: String, CaseIterable, Identifiable {
        case week = "Week"
        case month = "Maand"
        case all = "Alles"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        // Period Picker
                        PeriodPicker(selected: $selectedPeriod)

                        // Summary Cards
                        SummaryCards()

                        // Charts
                        if !filteredSessions.isEmpty {
                            PostureScoreChart(sessions: filteredSessions)
                            RemindersChart(sessions: filteredSessions)
                            DurationChart(sessions: filteredSessions)
                        } else {
                            EmptyStateView()
                        }

                        // Session List
                        if !filteredSessions.isEmpty {
                            SessionListView(sessions: filteredSessions)
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Statistieken")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var filteredSessions: [PostureSession] {
        let calendar = Calendar.current
        let now = Date()

        return settings.sessions.filter { session in
            switch selectedPeriod {
            case .week:
                return calendar.isDate(session.startDate, equalTo: now, toGranularity: .weekOfYear)
            case .month:
                return calendar.isDate(session.startDate, equalTo: now, toGranularity: .month)
            case .all:
                return true
            }
        }
    }
}

// MARK: - Subviews

struct PeriodPicker: View {
    @Binding var selected: StatisticsView.Period

    var body: some View {
        GlassCard(padding: 8) {
            Picker("", selection: $selected) {
                ForEach(StatisticsView.Period.allCases) { period in
                    Text(period.rawValue).tag(period)
                }
            }
            .pickerStyle(.segmented)
            .tint(.postureAccent)
        }
    }
}

struct SummaryCards: View {
    @EnvironmentObject var settings: Settings

    var body: some View {
        let sessions = settings.sessions
        let totalSessions = sessions.count
        let totalMinutes = sessions.reduce(0) { $0 + Int($1.duration / 60) }
        let totalReminders = sessions.reduce(0) { $0 + $1.reminderCount }
        let avgScore = sessions.isEmpty ? 0 : sessions.map { $0.averagePostureScore }.average * 100

        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            MetricCard(
                title: "Sessies",
                value: "\(totalSessions)",
                icon: "chart.bar.fill",
                color: .postureAccent
            )

            MetricCard(
                title: "Totaal Tijd",
                value: formatHours(totalMinutes),
                icon: "clock.fill",
                color: .green
            )

            MetricCard(
                title: "Herinneringen",
                value: "\(totalReminders)",
                icon: "bell.badge.fill",
                color: .orange
            )

            MetricCard(
                title: "Gem. Score",
                value: "\(Int(avgScore))%",
                icon: "figure.stand",
                color: avgScore > 70 ? .green : avgScore > 40 ? .orange : .red
            )
        }
    }

    private func formatHours(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 { return "\(hours)u \(mins)m" }
        return "\(mins)m"
    }
}

struct PostureScoreChart: View {
    let sessions: [PostureSession]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Houding Score")
                    .font(.headline)
                    .foregroundColor(.white)

                Chart {
                    ForEach(sessions.reversed()) { session in
                        LineMark(
                            x: .value("Datum", session.startDate),
                            y: .value("Score", session.averagePostureScore * 100)
                        )
                        .foregroundStyle(Color.postureAccent)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Datum", session.startDate),
                            y: .value("Score", session.averagePostureScore * 100)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.postureAccent.opacity(0.3), Color.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .frame(height: 200)
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel {
                            Text("\(value.as(Int.self) ?? 0)%")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
        }
    }
}

struct RemindersChart: View {
    let sessions: [PostureSession]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Herinneringen per Sessie")
                    .font(.headline)
                    .foregroundColor(.white)

                Chart {
                    ForEach(sessions.reversed()) { session in
                        BarMark(
                            x: .value("Datum", session.startDate),
                            y: .value("Herinneringen", session.reminderCount)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .cornerRadius(4)
                    }
                }
                .frame(height: 180)
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel {
                            Text("\(value.as(Int.self) ?? 0)")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
        }
    }
}

struct DurationChart: View {
    let sessions: [PostureSession]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Sessie Duur")
                    .font(.headline)
                    .foregroundColor(.white)

                Chart {
                    ForEach(sessions.reversed()) { session in
                        BarMark(
                            x: .value("Datum", session.startDate),
                            y: .value("Minuten", session.duration / 60)
                        )
                        .foregroundStyle(Color.green.gradient)
                        .cornerRadius(4)
                    }
                }
                .frame(height: 180)
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel {
                            Text("\(value.as(Int.self) ?? 0)m")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
        }
    }
}

struct SessionListView: View {
    let sessions: [PostureSession]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recente Sessies")
                    .font(.headline)
                    .foregroundColor(.white)

                ForEach(sessions.prefix(10)) { session in
                    SessionRow(session: session)
                    if session.id != sessions.prefix(10).last?.id {
                        DividerLine()
                    }
                }
            }
        }
    }
}

struct SessionRow: View {
    let session: PostureSession

    var body: some View {
        HStack(spacing: 16) {
            // Date
            VStack(alignment: .leading, spacing: 2) {
                Text(session.formattedDate)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                Text(session.formattedDuration)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            .frame(width: 100, alignment: .leading)

            // Score circle
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 4)
                    .frame(width: 40, height: 40)

                Circle()
                    .trim(from: 0, to: session.averagePostureScore)
                    .stroke(scoreColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(session.averagePostureScore * 100))")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.white)
            }

            // Reminders
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: "bell.badge")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text("\(session.reminderCount)")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                }
                Text("Herinneringen")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }

            Spacer()

            // Sensitivity badge
            Text(session.sensitivityUsed.rawValue.capitalized)
                .font(.caption2.weight(.medium))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(sensitivityColor.opacity(0.3))
                )
                .foregroundColor(sensitivityColor)
        }
        .padding(.vertical, 4)
    }

    private var scoreColor: Color {
        if session.averagePostureScore > 0.8 { return .green }
        if session.averagePostureScore > 0.5 { return .orange }
        return .red
    }

    private var sensitivityColor: Color {
        switch session.sensitivityUsed {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        GlassCard {
            VStack(spacing: 16) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 60, weight: .light))
                    .foregroundColor(.white.opacity(0.3))

                Text("Nog Geen Data")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)

                Text("Start een monitoring sessie op de Home-tab om statistieken te zien.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            .frame(height: 250)
        }
    }
}

// Preview
#Preview {
    StatisticsView()
        .environmentObject(Settings.shared)
        .environmentObject(PostureManager.shared)
}