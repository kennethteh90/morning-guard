import MorningGuardCore
import SwiftUI

struct MorningGoalView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.scenePhase) private var scenePhase

    let onCompleted: () -> Void

    @State private var todaySteps: Int?
    @State private var tickerTask: Task<Void, Never>?
    @State private var earlyCompleteNotice: String?
    @State private var earlyCompleteNoticeTask: Task<Void, Never>?
    @State private var bibleNavigationToolbarHidden = false
    @State private var isCompletingGoal = false
    @State private var stepsUnavailableMessage: String?

    private var config: MorningGoalConfig {
        appState.settingsStore.userSettings.morningGoal
    }

    private var progress: MorningGoalProgress? {
        appState.settingsStore.goalProgressStore.progress
    }

    var body: some View {
        Group {
            if config.type == .bibleChapter {
                bibleGoalLayout
            } else {
                nonBibleLayout
            }
        }
        .background(MGTheme.background)
        .navigationTitle(L10n.tr("goal.nav_title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityLabel(L10n.tr("goal.nav_title"))
        .task { await onAppearWork() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                appState.refreshGateAndShields()
                startTickerIfNeeded()
                if config.type == .stepCount {
                    Task { await refreshSteps() }
                }
            } else {
                stopTicker()
            }
        }
        .mgReadableDynamicType()
        .onChange(of: appState.gateService.evaluation) { _, _ in
            startTickerIfNeeded()
        }
        .onDisappear {
            stopTicker()
            if progress?.isComplete == true {
                appState.finalizeBibleReadingAfterGoalSessionIfNeeded()
            }
        }
    }

    private var bibleReadingProgressFraction: Double {
        guard morningGoalCompletionAllowed else { return 0 }
        let elapsed = Double(progress?.onScreenSeconds ?? 0)
        return min(1.0, max(0.0, elapsed / 60.0))
    }

    private var bibleGoalLayout: some View {
        VStack(spacing: 0) {
            if morningGoalCompletionAllowed && progress?.isComplete != true {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(MGTheme.hairline)
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: bibleGoalTimerReady
                                        ? [MGTheme.primaryAction, MGTheme.primaryAction]
                                        : [MGTheme.accent, Color(red: 0.96, green: 0.72, blue: 0.34)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * bibleReadingProgressFraction)
                            .animation(.easeInOut(duration: 0.6), value: bibleReadingProgressFraction)
                    }
                }
                .frame(height: 3)
                .accessibilityHidden(true)
            }
            if appState.gateService.evaluation.state == .inactive {
                outsideWindowBanner
                    .padding(.horizontal, MGTheme.standardPadding)
                    .padding(.top, 8)
            }
            BibleReadingScreen(
                browseOnly: false,
                showsGoalProgress: false,
                showsTranslationInToolbar: true,
                morningGoalTimerLabel: bibleGoalTimerLabel,
                morningGoalTimerReady: bibleGoalTimerReady,
                collapseToolbarOnScroll: true,
                navigationToolbarHidden: $bibleNavigationToolbarHidden
            )
            completionFooter
                .padding(.horizontal, MGTheme.standardPadding)
                .padding(.top, 10)
                .padding(.bottom, 14)
                .background(MGTheme.background)
            if MGDebugFlags.showDebugPanels {
                goalDebugFooter
                    .padding(.horizontal, MGTheme.standardPadding)
                    .padding(.bottom, MGTheme.standardPadding)
            }
        }
        .background(MGTheme.background.ignoresSafeArea())
    }

    private var nonBibleLayout: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if appState.gateService.evaluation.state == .inactive {
                    outsideWindowBanner
                }
                header
                switch config.type {
                case .timedFocus:
                    timedFocusBody
                case .stepCount:
                    stepBody
                case .bibleChapter:
                    EmptyView()
                }
                completionFooter
                if MGDebugFlags.showDebugPanels {
                    goalDebugFooter
                }
            }
            .padding(MGTheme.standardPadding)
        }
    }

    private var outsideWindowBanner: some View {
        MGCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.tr("goal.outside_window.title"))
                    .font(.headline)
                Text(L10n.tr("goal.outside_window.body"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if MGDebugFlags.showDebugPanels {
                    Button(L10n.tr("goal.activate_test_window")) {
                        appState.debugActivateTestWindow()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n.tr("a11y.goal.outside_window"))
    }

    private var goalDebugFooter: some View {
        MGCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.tr("goal.debug.section"))
                    .font(.caption.bold())
                Text(
                    L10n.tr(
                        "goal.debug.gate_format",
                        appState.gateService.evaluation.state.rawValue,
                        appState.gateService.evaluation.reason
                    )
                )
                .font(.caption2.monospaced())
                Text(
                    L10n.tr(
                        "goal.debug.can_complete_format",
                        String(appState.gateService.canComplete(currentSteps: todaySteps))
                    )
                )
                .font(.caption2.monospaced())
                HStack {
                    Button(L10n.tr("goal.debug.test_window")) { appState.debugActivateTestWindow() }
                    Button(L10n.tr("goal.debug.complete_goal")) { appState.debugForceCompleteGoal() }
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var header: some View {
        MGCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(headerTitle)
                    .font(MGTheme.titleFont)
                Text(headerSubtitle)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n.tr("a11y.goal.header"))
    }

    private var focusProgressFraction: Double {
        let elapsed = Double(progress?.onScreenSeconds ?? 0)
        let required = max(1.0, Double(config.focusMinutes * 60))
        return min(1.0, max(0.0, elapsed / required))
    }

    private var timedFocusBody: some View {
        MGCard(padding: 28) {
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(MGTheme.dawnTint.opacity(0.65))
                        .frame(width: 212, height: 212)

                    Circle()
                        .stroke(MGTheme.hairline, lineWidth: 10)
                        .frame(width: 184, height: 184)

                    Circle()
                        .trim(from: 0, to: max(0.015, focusProgressFraction))
                        .stroke(
                            LinearGradient(
                                colors: [MGTheme.accent, Color(red: 0.96, green: 0.74, blue: 0.35)],
                                startPoint: .topTrailing,
                                endPoint: .bottomLeading
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 184, height: 184)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.8), value: focusProgressFraction)

                    VStack(spacing: 6) {
                        Text(timerLabel)
                            .font(.system(size: 42, weight: .bold, design: .serif).monospacedDigit())
                            .foregroundStyle(.primary)
                            .accessibilityLabel(L10n.tr("a11y.goal.timer"))
                        Text(focusProgressFraction >= 1.0 ? "Ready" : "Remaining")
                            .font(.caption.weight(.semibold))
                            .textCase(.uppercase)
                            .tracking(0.8)
                            .foregroundStyle(MGTheme.inkSecondary)
                    }
                }

                VStack(spacing: 6) {
                    if let progress {
                        Text("\(MorningGoalTimeFormat.format(seconds: progress.onScreenSeconds)) of \(config.focusMinutes)m elapsed")
                            .font(.footnote.weight(.medium).monospacedDigit())
                            .foregroundStyle(MGTheme.forestText)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(MGTheme.forestTint, in: Capsule())
                    }
                    Text(L10n.tr("goal.timer.stay_open"))
                        .font(.subheadline)
                        .foregroundStyle(MGTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var stepProgressFraction: Double {
        let current = Double(todaySteps ?? 0)
        let target = max(1.0, Double(config.stepTarget))
        return min(1.0, max(0.0, current / target))
    }

    private var stepBody: some View {
        MGCard(padding: 24) {
            VStack(spacing: 18) {
                if appState.healthKitStepReader.isAvailable {
                    ZStack {
                        Circle()
                            .stroke(MGTheme.hairline, lineWidth: 10)
                            .frame(width: 172, height: 172)
                        Circle()
                            .trim(from: 0, to: max(0.015, stepProgressFraction))
                            .stroke(
                                MGTheme.primaryAction,
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .frame(width: 172, height: 172)
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: stepProgressFraction)

                        VStack(spacing: 4) {
                            Image(systemName: "figure.walk")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(MGTheme.primaryAction)
                            Text("\(todaySteps ?? 0)")
                                .font(.system(size: 32, weight: .bold, design: .serif).monospacedDigit())
                                .minimumScaleFactor(0.75)
                            Text("of \(config.stepTarget) steps")
                                .font(.caption)
                                .foregroundStyle(MGTheme.inkSecondary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(L10n.tr("a11y.goal.progress"))
                    }

                    Button {
                        Task { await refreshSteps() }
                    } label: {
                        Label(L10n.tr("goal.steps.refresh"), systemImage: "arrow.clockwise")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(MGTheme.primaryAction)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(MGTheme.forestTint, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(isCompletingGoal)
                    .mgMinimumTapTarget()
                    .accessibilityLabel(L10n.tr("a11y.goal.refresh_steps"))
                    .accessibilityHint(L10n.tr("a11y.goal.refresh_steps.hint"))

                    if let stepsUnavailableMessage {
                        Text(stepsUnavailableMessage)
                            .font(.caption)
                            .foregroundStyle(MGTheme.error)
                            .multilineTextAlignment(.center)
                            .accessibilityLabel(stepsUnavailableMessage)
                    }
                } else {
                    Text(L10n.tr("goal.steps.unavailable"))
                        .font(.subheadline)
                        .foregroundStyle(MGTheme.inkSecondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    /// Matches Home: morning goal can only be finished while the gate is locked for the morning window.
    private var morningGoalCompletionAllowed: Bool {
        let evaluation = appState.gateService.evaluation
        return evaluation.state == .locked && evaluation.reason == "morning_window"
    }

    private var completionFooter: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let progress {
                if progress.isComplete {
                    goalCompleteCard
                } else if !morningGoalCompletionAllowed {
                    EmptyView()
                } else if config.type == .bibleChapter {
                    if let earlyCompleteNotice {
                        Text(earlyCompleteNotice)
                            .font(.callout)
                            .foregroundStyle(MGTheme.error)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .transition(.opacity)
                    }
                    Button {
                        attemptCompleteGoal()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: bibleGoalTimerReady ? "checkmark.circle.fill" : "clock")
                                .font(.subheadline.weight(.semibold))
                            Text(L10n.tr("goal.complete_button"))
                        }
                    }
                    .buttonStyle(
                        MGPrimaryButtonStyle(
                            backgroundColor: bibleGoalTimerReady ? MGTheme.primaryAction : MGTheme.disabledControl,
                            foregroundColor: bibleGoalTimerReady ? MGTheme.onAccent : MGTheme.inkSecondary
                        )
                    )
                    .disabled(isCompletingGoal)
                    .accessibilityLabel(L10n.tr("a11y.goal.complete"))
                    .accessibilityHint(L10n.tr("a11y.goal.complete.hint"))
                } else {
                    if config.type != .timedFocus {
                        Text(progressLabel(progress: progress))
                            .font(.callout)
                            .foregroundStyle(MGTheme.inkSecondary)
                            .accessibilityLabel(L10n.tr("a11y.goal.progress"))
                    }
                    if appState.gateService.canComplete(currentSteps: todaySteps) {
                        Button {
                            completeGoalExplicitly()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                Text(L10n.tr("goal.complete_button"))
                            }
                        }
                        .buttonStyle(MGPrimaryButtonStyle())
                        .disabled(isCompletingGoal)
                        .accessibilityLabel(L10n.tr("a11y.goal.complete"))
                        .accessibilityHint(L10n.tr("a11y.goal.complete.hint"))
                    } else if config.type != .timedFocus {
                        Text(completionHint)
                            .font(.caption)
                            .foregroundStyle(MGTheme.inkSecondary)
                    }
                }
            }
        }
    }

    private var goalCompleteCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SunriseLandscape(mood: .morningUnlocked)
                .frame(height: 112)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 12) {
                Label(L10n.tr("goal.complete.success_title"), systemImage: "checkmark.seal.fill")
                    .font(MGTheme.editorialTitleFont)
                    .foregroundStyle(MGTheme.primaryAction)
                    .accessibilityAddTraits(.isHeader)
                Text(
                    config.type == .bibleChapter
                        ? L10n.tr("goal.complete.success_bible")
                        : L10n.tr("goal.complete.success_other")
                )
                .font(.subheadline)
                .foregroundStyle(MGTheme.inkSecondary)
                Button {
                    leaveGoalScreen()
                } label: {
                    Text(L10n.tr("goal.back_home"))
                }
                .buttonStyle(MGPrimaryButtonStyle())
                .accessibilityLabel(L10n.tr("a11y.goal.back_home"))
                .accessibilityHint(L10n.tr("a11y.goal.back_home.hint"))
            }
            .padding(MGTheme.standardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(MGTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MGTheme.cardCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: MGTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(MGTheme.hairline, lineWidth: 1)
        )
    }

    private var completionHint: String {
        switch config.type {
        case .bibleChapter:
            return L10n.tr("goal.hint.bible")
        case .timedFocus:
            return L10n.tr("goal.hint.timed")
        case .stepCount:
            return L10n.tr("goal.hint.steps")
        }
    }

    private func attemptCompleteGoal() {
        guard !isCompletingGoal else { return }
        guard morningGoalCompletionAllowed else {
            showEarlyCompleteNotice(L10n.tr("goal.error.outside_morning_window"))
            MGHaptics.warning()
            return
        }
        if appState.gateService.canComplete(currentSteps: todaySteps) {
            completeGoalExplicitly()
            return
        }
        guard config.type == .bibleChapter else { return }
        let remaining = max(0, 60 - (progress?.onScreenSeconds ?? 0))
        showEarlyCompleteNotice(L10n.tr("goal.error.reading_seconds_remaining", remaining))
        MGHaptics.warning()
    }

    private func showEarlyCompleteNotice(_ message: String) {
        earlyCompleteNoticeTask?.cancel()
        withAnimation { earlyCompleteNotice = message }
        earlyCompleteNoticeTask = Task {
            try? await Task.sleep(for: .seconds(4))
            await MainActor.run {
                withAnimation { earlyCompleteNotice = nil }
            }
        }
    }

    private func completeGoalExplicitly() {
        guard !isCompletingGoal else { return }
        guard progress?.isComplete != true else { return }
        isCompletingGoal = true
        defer { isCompletingGoal = false }
        earlyCompleteNoticeTask?.cancel()
        earlyCompleteNotice = nil
        appState.gateService.markComplete()
        appState.shieldController.refreshShields()
        MGHaptics.success()
        AppMonitoring.errorReporter.breadcrumb(category: "morning_gate", message: "goal_completed")
        stopTicker()
        Task { await appState.userDataSync.syncMorningHistoryIfSignedIn() }
    }

    private func leaveGoalScreen() {
        appState.finalizeBibleReadingAfterGoalSessionIfNeeded()
        onCompleted()
    }

    private var headerTitle: String {
        switch config.type {
        case .bibleChapter: L10n.tr("goal.header.bible")
        case .timedFocus: L10n.tr("goal.header.timed")
        case .stepCount: L10n.tr("goal.header.steps")
        }
    }

    private var bibleGoalTimerReady: Bool {
        morningGoalCompletionAllowed && appState.gateService.canComplete(currentSteps: todaySteps)
    }

    private var bibleGoalTimerLabel: String {
        if !morningGoalCompletionAllowed {
            return L10n.tr("goal.timer.outside_window")
        }
        if bibleGoalTimerReady {
            return L10n.tr("goal.timer.reading_ready")
        }
        let remaining = max(0, 60 - (progress?.onScreenSeconds ?? 0))
        let minutes = remaining / 60
        let seconds = remaining % 60
        return L10n.tr("goal.timer.reading_remaining_format", minutes, seconds)
    }

    private var headerSubtitle: String {
        switch config.type {
        case .bibleChapter:
            return L10n.tr(
                "goal.detail.bible_format",
                config.bibleChapter,
                BibleCanon.chapterCount(bookName: config.bibleBook)
            )
        case .timedFocus:
            return L10n.tr("goal.detail.timed_format", config.focusMinutes)
        case .stepCount:
            return L10n.tr("goal.detail.steps_format", config.stepTarget)
        }
    }

    private var timerLabel: String {
        let elapsed = progress?.onScreenSeconds ?? 0
        let required = config.type == .timedFocus ? config.focusMinutes * 60 : 60
        let remaining = max(0, required - elapsed)
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func progressLabel(progress: MorningGoalProgress) -> String {
        switch config.type {
        case .bibleChapter:
            return L10n.tr("goal.progress.reading_format", progress.onScreenSeconds)
        case .timedFocus:
            return L10n.tr("goal.progress.focus_format", progress.onScreenSeconds, config.focusMinutes * 60)
        case .stepCount:
            return L10n.tr("goal.progress.steps_format", progress.stepsAccumulated, config.stepTarget)
        }
    }

    private func onAppearWork() async {
        appState.refreshGateAndShields()
        _ = appState.gateService.startGoalIfNeeded()
        if config.type == .stepCount {
            try? await appState.healthKitStepReader.requestAuthorization()
            await refreshSteps()
        }
        startTickerIfNeeded()
    }

    private func refreshSteps() async {
        stepsUnavailableMessage = nil
        do {
            let steps = try await appState.healthKitStepReader.todayStepCount()
            todaySteps = steps
            appState.gateService.syncStepCount(steps)
            appState.shieldController.refreshShields()
        } catch {
            stepsUnavailableMessage = error.localizedDescription
        }
    }

    private func startTickerIfNeeded() {
        guard config.type != .stepCount else { return }
        stopTicker()
        guard morningGoalCompletionAllowed else { return }
        tickerTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                await MainActor.run {
                    guard morningGoalCompletionAllowed else {
                        stopTicker()
                        return
                    }
                    appState.gateService.incrementOnScreenSeconds()
                    appState.shieldController.refreshShields()
                }
            }
        }
    }

    private func stopTicker() {
        tickerTask?.cancel()
        tickerTask = nil
    }
}
