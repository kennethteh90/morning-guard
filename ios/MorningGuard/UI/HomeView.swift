import MorningGuardCore
import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme

    @State private var peaceActionInFlight = false

    let onOpenGoal: () -> Void
    let onOpenBibleReader: () -> Void
    let onOpenHighlights: () -> Void
    let onOpenStats: () -> Void
    let onOpenSettings: () -> Void
    let onOpenAccount: () -> Void
    let onOpenEmergency: () -> Void

    private var evaluation: GateEvaluation {
        appState.gateService.evaluation
    }

    private var peaceActive: Bool {
        appState.peaceSessionService.activeUntilEpochMs != nil
    }

    private var sunriseMood: SunriseMood {
        if peaceActive || evaluation.reason == "peace_session" {
            return .peaceMist
        }
        switch evaluation.state {
        case .locked:
            return .dawnLocked
        case .unlocked:
            return .morningUnlocked
        case .inactive:
            return .twilightInactive
        }
    }

    private var currentStreak: Int {
        let todayKey = LocalDayCalendar.dateKey(for: Date())
        return MorningStreakCalculator.currentCompletedStreak(
            history: appState.settingsStore.goalProgressStore.morningHistory,
            todayKey: todayKey
        )
    }

    private var highlightCount: Int {
        appState.bibleHighlightStore.highlights.count
    }

    private var currentBibleSummary: String {
        let goal = appState.settingsStore.userSettings.morningGoal
        let trans = goal.bibleTranslation.uppercased()
        return "\(goal.bibleBook) \(goal.bibleChapter) · \(trans)"
    }

    private var streakBadgeText: String? {
        guard currentStreak > 0 else { return nil }
        return currentStreak == 1 ? "1 day" : "\(currentStreak) days"
    }

    private var highlightsBadgeText: String? {
        guard highlightCount > 0 else { return nil }
        return "\(highlightCount)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if MGDebugFlags.showDebugPanels {
                    debugBuildBanner
                }

                // Editorial Greeting & Morning Window Eyebrow
                VStack(alignment: .leading, spacing: 4) {
                    Text(morningEyebrow)
                        .font(.caption.weight(.semibold))
                        .tracking(0.8)
                        .textCase(.uppercase)
                        .foregroundStyle(MGTheme.inkSecondary)
                    Text(L10n.tr("home.title"))
                        .font(MGTheme.editorialHeroFont)
                        .foregroundStyle(.primary)
                        .accessibilityAddTraits(.isHeader)
                }
                .padding(.top, 2)

                // Hero Sunrise Card
                sunriseHero

                // Peace Break (Active or Offered)
                if peaceActive, let until = appState.peaceSessionService.activeUntilEpochMs {
                    peaceActiveCard(until: until)
                } else if PeaceSessionPolicy.canOfferPeaceBreak(evaluation: evaluation, peaceSessionActive: peaceActive) {
                    MGCard(padding: 16) {
                        Button {
                            performPeaceAction { appState.startOrExtendPeaceSession() }
                        } label: {
                            MGListNavigationRow(
                                title: L10n.tr("home.peace_break.start"),
                                systemImage: "leaf.fill",
                                subtitle: "Pause distracting apps for 1 hour",
                                iconTint: MGTheme.primaryAction,
                                iconBackground: MGTheme.forestTint
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(peaceActionInFlight)
                        .accessibilityLabel(L10n.tr("a11y.home.peace_break"))
                        .accessibilityHint(L10n.tr("a11y.home.peace_break.hint"))
                    }
                }

                // Scripture Reading Card
                MGCard(padding: 16) {
                    Button(action: onOpenBibleReader) {
                        MGListNavigationRow(
                            title: L10n.tr("home.read_bible"),
                            systemImage: "book.pages.fill",
                            subtitle: currentBibleSummary,
                            iconTint: MGTheme.accent,
                            iconBackground: MGTheme.dawnTint
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.tr("a11y.home.read_bible"))
                    .accessibilityHint(L10n.tr("a11y.home.read_bible.hint"))
                }

                // Insights & Highlights Group
                MGCard(padding: 0) {
                    VStack(spacing: 0) {
                        Button(action: onOpenStats) {
                            MGListNavigationRow(
                                title: L10n.tr("home.streak_stats"),
                                systemImage: "flame.fill",
                                subtitle: currentStreak > 0
                                    ? "Your daily rhythm"
                                    : "Track your consistency",
                                badge: streakBadgeText,
                                iconTint: MGTheme.accent,
                                iconBackground: MGTheme.dawnTint
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 15)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.tr("a11y.home.stats"))
                        .accessibilityHint(L10n.tr("a11y.home.stats.hint"))

                        Divider()
                            .overlay(MGTheme.hairline)
                            .padding(.leading, 66)

                        Button(action: onOpenHighlights) {
                            MGListNavigationRow(
                                title: L10n.tr("home.highlights"),
                                systemImage: "bookmark.fill",
                                subtitle: highlightCount == 0
                                    ? "Save verses as you read"
                                    : (highlightCount == 1 ? "1 saved passage" : "\(highlightCount) saved passages"),
                                badge: highlightsBadgeText,
                                iconTint: MGTheme.forestText,
                                iconBackground: MGTheme.forestTint
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 15)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.tr("a11y.home.highlights"))
                        .accessibilityHint(L10n.tr("a11y.home.highlights.hint"))
                    }
                }

                // Low-emphasis Emergency Bypass Link
                if evaluation.state == .locked, evaluation.reason == "morning_window" {
                    Button(action: onOpenEmergency) {
                        HStack(spacing: 6) {
                            Image(systemName: "key.fill")
                                .font(.caption)
                            Text(L10n.tr("home.emergency_bypass"))
                                .font(.subheadline.weight(.medium))
                        }
                        .foregroundStyle(MGTheme.inkSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .mgMinimumTapTarget()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.tr("a11y.home.emergency"))
                    .accessibilityHint(L10n.tr("a11y.home.emergency.hint"))
                }
            }
            .padding(.horizontal, MGTheme.standardPadding)
            .padding(.bottom, 28)
        }
        .background(MGTheme.background.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: onOpenAccount) {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(MGTheme.forestText)
                }
                .mgMinimumTapTarget()
                .accessibilityLabel(L10n.tr("a11y.home.account"))
                .accessibilityHint(L10n.tr("a11y.home.account.hint"))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onOpenSettings) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(MGTheme.forestText)
                }
                .mgMinimumTapTarget()
                .accessibilityLabel(L10n.tr("a11y.home.settings"))
                .accessibilityHint(L10n.tr("a11y.home.settings.hint"))
            }
        }
        .onAppear {
            appState.refreshGateAndShields()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                appState.refreshGateAndShields()
            }
        }
        .mgReadableDynamicType()
    }

    private var morningEyebrow: String {
        "Morning window · \(windowDescription)"
    }

    private var sunriseHero: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .top) {
                SunriseLandscape(mood: sunriseMood)
                    .frame(height: 178)
                    .accessibilityHidden(true)

                // Top status & streak pills floating softly over sky
                HStack(spacing: 8) {
                    statusPill
                    Spacer(minLength: 8)
                    if currentStreak > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color(red: 1.0, green: 0.78, blue: 0.36))
                            Text("\(currentStreak)d")
                                .font(.caption.weight(.bold).monospacedDigit())
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.40), in: Capsule())
                        .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.5))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
            }

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(gateTitle)
                        .font(MGTheme.editorialTitleFont)
                        .foregroundStyle(.primary)
                    Text(gateSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(MGTheme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(L10n.tr("a11y.home.gate_status"))
                .accessibilityValue("\(gateTitle). \(gateSubtitle)")
                .accessibilityHint(L10n.tr("a11y.home.gate_status.hint"))

                if !peaceActive, evaluation.state == .locked, evaluation.reason == "morning_window" {
                    Button(action: onOpenGoal) {
                        HStack(spacing: 8) {
                            Image(systemName: "sunrise.fill")
                                .font(.subheadline.weight(.semibold))
                            Text(L10n.tr("home.start_goal"))
                        }
                    }
                    .buttonStyle(MGPrimaryButtonStyle())
                    .accessibilityLabel(L10n.tr("a11y.home.start_goal"))
                    .accessibilityHint(L10n.tr("a11y.home.start_goal.hint"))
                }
            }
            .padding(MGTheme.standardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(MGTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(MGTheme.hairline, lineWidth: 1)
        )
        .shadow(
            color: colorScheme == .dark ? .clear : Color.black.opacity(0.06),
            radius: 18,
            x: 0,
            y: 8
        )
    }

    private var statusPill: some View {
        HStack(spacing: 5) {
            Image(systemName: gateIcon)
                .font(.caption2.weight(.semibold))
            Text(statusPillTitle)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.black.opacity(0.40), in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.5))
    }

    private var statusPillTitle: String {
        switch evaluation.reason {
        case "peace_session": return "Peace break"
        case "morning_window": return "Active gate"
        case "goal_complete": return "Goal complete"
        case "emergency_bypass": return "Bypassed"
        default:
            switch evaluation.state {
            case .locked: return "Active gate"
            case .unlocked: return "Unlocked"
            case .inactive: return "Resting"
            }
        }
    }

    private func peaceActiveCard(until: Int64) -> some View {
        let remainingMin = max(1, Int((until - nowMs()) / 60_000))
        return MGCard(padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(L10n.tr("home.peace_break.title"), systemImage: "leaf.fill")
                        .font(.headline)
                        .foregroundStyle(MGTheme.primaryAction)
                    Spacer()
                    Text("\(remainingMin)m left")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(MGTheme.primaryAction)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(MGTheme.forestTint, in: Capsule())
                }
                Text(L10n.tr("home.peace_break.remaining_format", remainingMin))
                    .font(.subheadline)
                    .foregroundStyle(MGTheme.inkSecondary)
                HStack(spacing: 12) {
                    Button(L10n.tr("home.peace_break.end")) {
                        performPeaceAction { appState.endPeaceSession() }
                    }
                    .buttonStyle(.plain)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(MGTheme.inkSecondary)
                    .disabled(peaceActionInFlight)
                    .mgMinimumTapTarget()
                    .accessibilityLabel(L10n.tr("a11y.home.end_peace_break"))
                    .accessibilityHint(L10n.tr("a11y.home.end_peace_break.hint"))

                    Spacer()

                    Button(L10n.tr("home.peace_break.extend")) {
                        performPeaceAction { appState.startOrExtendPeaceSession() }
                    }
                    .buttonStyle(.plain)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(MGTheme.primaryAction)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(MGTheme.forestTint, in: Capsule())
                    .disabled(peaceActionInFlight)
                    .accessibilityLabel(L10n.tr("a11y.home.extend_peace_break"))
                    .accessibilityHint(L10n.tr("a11y.home.extend_peace_break.hint"))
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(L10n.tr("a11y.home.peace_section"))
        }
    }

    private var gateTitle: String {
        switch evaluation.reason {
        case "peace_session": return L10n.tr("home.gate.peace_session")
        case "morning_window": return L10n.tr("home.gate.morning_locked")
        case "goal_complete": return L10n.tr("home.gate.unlocked")
        case "emergency_bypass": return L10n.tr("home.gate.unlocked")
        default:
            switch evaluation.state {
            case .locked: return L10n.tr("home.gate.morning_locked")
            case .unlocked: return L10n.tr("home.gate.unlocked")
            case .inactive: return L10n.tr("home.gate.outside_window")
            }
        }
    }

    private var gateIcon: String {
        switch evaluation.reason {
        case "peace_session": return "leaf.fill"
        default:
            switch evaluation.state {
            case .locked: return "lock.fill"
            case .unlocked: return "sun.max.fill"
            case .inactive: return "moon.stars.fill"
            }
        }
    }

    private var gateSubtitle: String {
        switch evaluation.reason {
        case "peace_session":
            return L10n.tr("home.subtitle.peace_session")
        case "morning_window":
            return L10n.tr("home.subtitle.morning_window")
        case "goal_complete":
            return L10n.tr("home.subtitle.goal_complete")
        case "emergency_bypass":
            return L10n.tr("home.subtitle.emergency_bypass")
        default:
            let w = appState.settingsStore.userSettings.morningWindow
            let startStr = String(format: "%02d:%02d", w.startHour, w.startMinute)
            return "Apps stay unlocked until \(startStr)."
        }
    }

    private var windowDescription: String {
        let w = appState.settingsStore.userSettings.morningWindow
        return String(format: "%02d:%02d – %02d:%02d", w.startHour, w.startMinute, w.endHour, w.endMinute)
    }

    private func nowMs() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }

    private func performPeaceAction(_ action: () -> Void) {
        guard !peaceActionInFlight else { return }
        peaceActionInFlight = true
        action()
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            await MainActor.run { peaceActionInFlight = false }
        }
    }

    private var debugBuildBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "ladybug.fill")
            Text(L10n.tr("home.debug.banner"))
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(MGTheme.accent)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MGTheme.dawnTint, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityLabel(L10n.tr("home.debug.banner"))
    }
}
