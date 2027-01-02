import MorningGuardCore
import SwiftUI

struct StatsView: View {
    @Environment(AppState.self) private var appState

    private var state: StatsUiState {
        StatsUiState.make(
            settings: appState.settingsStore.userSettings,
            goalStore: appState.settingsStore.goalProgressStore
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Hero Streak + 7-Day Morning Rhythm Card
                heroStreakCard

                // Primary Metrics Grid (non-redundant: Current streak is hero above)
                HStack(spacing: 12) {
                    statCard(
                        icon: "trophy.fill",
                        tint: MGTheme.forestText,
                        tintBg: MGTheme.forestTint,
                        label: L10n.tr("stats.best_streak"),
                        value: formatDays(state.bestStreak)
                    )
                    statCard(
                        icon: "checkmark.seal.fill",
                        tint: MGTheme.forestText,
                        tintBg: MGTheme.forestTint,
                        label: L10n.tr("stats.goals_completed"),
                        value: "\(state.completedDays)"
                    )
                }

                if state.showTimeOnGoalStat {
                    HStack(spacing: 12) {
                        statCard(
                            icon: "sunrise.fill",
                            tint: MGTheme.accent,
                            tintBg: MGTheme.dawnTint,
                            label: L10n.tr("stats.time_on_goal"),
                            value: MorningGoalTimeFormat.format(seconds: state.totalGoalTimeSeconds)
                        )
                        statCard(
                            icon: "book.pages.fill",
                            tint: MGTheme.forestText,
                            tintBg: MGTheme.forestTint,
                            label: L10n.tr("stats.bible_reading_total"),
                            value: MorningGoalTimeFormat.format(seconds: state.totalBibleReadingSeconds)
                        )
                    }
                } else {
                    statCard(
                        icon: "book.pages.fill",
                        tint: MGTheme.forestText,
                        tintBg: MGTheme.forestTint,
                        label: L10n.tr("stats.bible_reading_total"),
                        value: MorningGoalTimeFormat.format(seconds: state.totalBibleReadingSeconds)
                    )
                }

                if state.showStepsStat {
                    HStack(spacing: 12) {
                        statCard(
                            icon: "figure.walk",
                            tint: MGTheme.forestText,
                            tintBg: MGTheme.forestTint,
                            label: L10n.tr("stats.steps_today"),
                            value: "\(state.todaySteps)"
                        )
                        statCard(
                            icon: "figure.walk.motion",
                            tint: MGTheme.accent,
                            tintBg: MGTheme.dawnTint,
                            label: L10n.tr("stats.steps_total"),
                            value: "\(state.totalGoalSteps)"
                        )
                    }
                }

                if state.bypassDays > 0 {
                    statCard(
                        icon: "key.fill",
                        tint: MGTheme.inkSecondary,
                        tintBg: MGTheme.surfaceSubtle,
                        label: L10n.tr("stats.emergency_bypass"),
                        value: "\(state.bypassDays)"
                    )
                }

                Text(state.leadCopy)
                    .font(.footnote)
                    .foregroundStyle(MGTheme.inkSecondary)
                    .accessibilityLabel(L10n.tr("a11y.stats.lead"))

                // Recent Morning History
                if state.recent.isEmpty {
                    MGCard {
                        Text(L10n.tr("stats.empty_history"))
                            .font(.subheadline)
                            .foregroundStyle(MGTheme.inkSecondary)
                            .accessibilityLabel(L10n.tr("stats.empty_history"))
                    }
                } else {
                    Text(L10n.tr("stats.history"))
                        .font(MGTheme.editorialSectionFont)
                        .padding(.top, 4)
                        .accessibilityAddTraits(.isHeader)

                    MGCard(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(Array(state.recent.enumerated()), id: \.element.id) { index, record in
                                historyRow(record)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                if index < state.recent.count - 1 {
                                    Divider()
                                        .overlay(MGTheme.hairline)
                                        .padding(.leading, 16)
                                }
                            }
                        }
                    }
                }
            }
            .padding(MGTheme.standardPadding)
        }
        .background(MGTheme.background.ignoresSafeArea())
        .navigationTitle(L10n.tr("stats.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityLabel(L10n.tr("a11y.stats.title"))
        .accessibilityHint(L10n.tr("a11y.stats.title.hint"))
        .mgReadableDynamicType()
    }

    private var heroStreakCard: some View {
        MGCard(padding: 20) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Last 7 mornings")
                            .font(.caption.weight(.semibold))
                            .textCase(.uppercase)
                            .tracking(0.7)
                            .foregroundStyle(MGTheme.inkSecondary)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(state.currentStreak)")
                                .font(.system(size: 38, weight: .bold, design: .serif).monospacedDigit())
                                .foregroundStyle(.primary)
                            Text(state.currentStreak == 1 ? "day streak" : "day streak")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(MGTheme.inkSecondary)
                        }
                    }
                    Spacer()
                    Image(systemName: "sun.horizon.fill")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(MGTheme.accent.opacity(0.85))
                }

                // 7-day visual rhythm dots
                HStack(spacing: 0) {
                    ForEach(state.lastSevenDays) { day in
                        VStack(spacing: 6) {
                            ZStack {
                                switch day.outcome {
                                case .goalCompleted:
                                    Circle()
                                        .fill(MGTheme.primaryAction)
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "checkmark")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.white)
                                case .emergencyBypass:
                                    Circle()
                                        .fill(MGTheme.dawnTint)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle().strokeBorder(MGTheme.accent.opacity(0.6), lineWidth: 1.5)
                                        )
                                    Image(systemName: "key.fill")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(MGTheme.accent)
                                case nil:
                                    Circle()
                                        .fill(MGTheme.surfaceSubtle)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle()
                                                .strokeBorder(
                                                    day.isToday ? MGTheme.accent : MGTheme.hairline,
                                                    style: StrokeStyle(lineWidth: day.isToday ? 1.5 : 1, dash: day.isToday ? [3, 2] : [])
                                                )
                                        )
                                }
                            }
                            Text(day.shortWeekday)
                                .font(.caption2.weight(day.isToday ? .bold : .medium))
                                .foregroundStyle(day.isToday ? .primary : MGTheme.inkSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                // Subtle legend for rhythm symbols
                HStack(spacing: 14) {
                    HStack(spacing: 5) {
                        Circle().fill(MGTheme.primaryAction).frame(width: 7, height: 7)
                        Text("Goal complete")
                    }
                    HStack(spacing: 5) {
                        Circle().fill(MGTheme.accent).frame(width: 7, height: 7)
                        Text("Emergency bypass")
                    }
                }
                .font(.caption2)
                .foregroundStyle(MGTheme.inkSecondary)
            }
        }
    }

    private func statCard(icon: String, tint: Color, tintBg: Color, label: String, value: String) -> some View {
        MGCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(tintBg)
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(tint)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(value)
                        .font(MGTheme.metricFont)
                        .foregroundStyle(.primary)
                        .minimumScaleFactor(0.75)
                        .lineLimit(1)
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(MGTheme.inkSecondary)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }

    private func historyRow(_ record: MorningDayRecord) -> some View {
        let isComplete = record.outcome == .goalCompleted
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(formatHumanDate(record.dateKey))
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                if state.showTimeOnGoalStat, record.timeOnGoalSeconds > 0 {
                    Text(MorningGoalTimeFormat.format(seconds: record.timeOnGoalSeconds))
                        .font(.caption)
                        .foregroundStyle(MGTheme.inkSecondary)
                }
                if state.showStepsStat, record.stepsOnGoal > 0 {
                    Text(L10n.tr("stats.steps_row_format", record.stepsOnGoal))
                        .font(.caption)
                        .foregroundStyle(MGTheme.inkSecondary)
                }
            }
            Spacer()
            Text(
                isComplete
                    ? L10n.tr("stats.outcome.completed")
                    : L10n.tr("stats.outcome.bypass")
            )
            .font(.caption.weight(.semibold))
            .foregroundStyle(isComplete ? MGTheme.primaryAction : MGTheme.accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(isComplete ? MGTheme.forestTint : MGTheme.dawnTint, in: Capsule())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n.tr("a11y.stats.history_row"))
        .accessibilityValue(
            "\(record.dateKey). \(isComplete ? L10n.tr("stats.outcome.completed") : L10n.tr("stats.outcome.bypass"))"
        )
    }

    private func formatDays(_ count: Int) -> String {
        count == 1 ? "1 day" : "\(count) days"
    }

    private func formatHumanDate(_ dateKey: String) -> String {
        let parser = DateFormatter()
        parser.calendar = Calendar(identifier: .gregorian)
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: dateKey) else { return dateKey }
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "Today" }
        if cal.isDateInYesterday(date) { return "Yesterday" }
        let out = DateFormatter()
        out.dateFormat = "EEE, MMM d"
        return out.string(from: date)
    }
}

private struct SevenDaySlot: Identifiable {
    let id: String
    let shortWeekday: String
    let outcome: MorningDayOutcome?
    let isToday: Bool
}

private struct StatsUiState {
    var morningGoalType: GoalType
    var currentStreak: Int
    var bestStreak: Int
    var completedDays: Int
    var bypassDays: Int
    var totalGoalTimeSeconds: Int
    var totalBibleReadingSeconds: Int
    var todaySteps: Int
    var totalGoalSteps: Int
    var recent: [MorningDayRecord]
    var lastSevenDays: [SevenDaySlot]

    var showTimeOnGoalStat: Bool { morningGoalType != .stepCount }
    var showStepsStat: Bool { morningGoalType == .stepCount }

    var leadCopy: String {
        if showStepsStat {
            return L10n.tr("stats.lead.steps")
        }
        return L10n.tr("stats.lead.time")
    }

    static func make(settings: UserSettings, goalStore: GoalProgressStore) -> StatsUiState {
        let today = Date()
        let todayKey = LocalDayCalendar.dateKey(for: today)
        let history = goalStore.morningHistory
        let progress = goalStore.progress
        let goalType = settings.morningGoal.type
        let activeProgress = progress.flatMap { !$0.isComplete && $0.dateKey == todayKey ? $0 : nil }
        let activeSeconds = goalType != .stepCount ? activeProgress?.onScreenSeconds : nil
        let activeSteps = goalType == .stepCount ? activeProgress?.stepsAccumulated : nil

        let outcomeByDate = Dictionary(uniqueKeysWithValues: history.map { ($0.dateKey, $0.outcome) })
        let cal = Calendar.current
        let weekdayFmt = DateFormatter()
        weekdayFmt.dateFormat = "EEEEE"
        let slots: [SevenDaySlot] = (-6...0).compactMap { offset in
            guard let date = cal.date(byAdding: .day, value: offset, to: today) else { return nil }
            let key = LocalDayCalendar.dateKey(for: date)
            return SevenDaySlot(
                id: key,
                shortWeekday: weekdayFmt.string(from: date),
                outcome: outcomeByDate[key],
                isToday: offset == 0
            )
        }

        return StatsUiState(
            morningGoalType: goalType,
            currentStreak: MorningStreakCalculator.currentCompletedStreak(history: history, todayKey: todayKey),
            bestStreak: MorningStreakCalculator.bestCompletedStreak(history: history),
            completedDays: MorningStreakCalculator.countOutcome(history: history, outcome: .goalCompleted),
            bypassDays: MorningStreakCalculator.countOutcome(history: history, outcome: .emergencyBypass),
            totalGoalTimeSeconds: goalType == .stepCount ? 0 : MorningStreakCalculator.totalGoalTimeSeconds(
                dailySeconds: goalStore.goalTimeSecondsByDate,
                history: history,
                activeProgressSeconds: activeSeconds,
                activeDateKey: activeSeconds != nil ? todayKey : nil
            ),
            totalBibleReadingSeconds: MorningStreakCalculator.totalBibleReadingSeconds(
                dailySeconds: goalStore.bibleReadingSecondsByDate
            ),
            todaySteps: goalType == .stepCount
                ? (activeSteps ?? goalStore.goalStepsByDate[todayKey]
                    ?? history.first { $0.dateKey == todayKey }?.stepsOnGoal ?? 0)
                : 0,
            totalGoalSteps: goalType == .stepCount
                ? MorningStreakCalculator.totalGoalSteps(
                    dailySteps: goalStore.goalStepsByDate,
                    history: history,
                    activeProgressSteps: activeSteps,
                    activeDateKey: activeSteps != nil ? todayKey : nil
                )
                : 0,
            recent: history.sorted { $0.dateKey > $1.dateKey },
            lastSevenDays: slots
        )
    }
}
