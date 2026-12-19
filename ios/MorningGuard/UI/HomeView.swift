import MorningGuardCore
import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.scenePhase) private var scenePhase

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

    var body: some View {
        List {
            if MGDebugFlags.showDebugPanels {
                Section {
                    debugBuildBanner
                }
            }

            Section {
                sunriseHero
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section {
                listNavButton(
                    title: L10n.tr("home.read_bible"),
                    systemImage: "book.fill",
                    accessibilityLabel: L10n.tr("a11y.home.read_bible"),
                    accessibilityHint: L10n.tr("a11y.home.read_bible.hint"),
                    action: onOpenBibleReader
                )
            }

            if peaceActive, let until = appState.peaceSessionService.activeUntilEpochMs {
                peaceActiveSection(until: until)
            } else if PeaceSessionPolicy.canOfferPeaceBreak(evaluation: evaluation, peaceSessionActive: peaceActive) {
                Section {
                    listNavButton(
                        title: L10n.tr("home.peace_break.start"),
                        systemImage: "timer",
                        accessibilityLabel: L10n.tr("a11y.home.peace_break"),
                        accessibilityHint: L10n.tr("a11y.home.peace_break.hint"),
                        action: { performPeaceAction { appState.startOrExtendPeaceSession() } }
                    )
                }
            }

            Section {
                listNavButton(
                    title: L10n.tr("home.streak_stats"),
                    systemImage: "chart.bar",
                    accessibilityLabel: L10n.tr("a11y.home.stats"),
                    accessibilityHint: L10n.tr("a11y.home.stats.hint"),
                    action: onOpenStats
                )
                listNavButton(
                    title: L10n.tr("home.highlights"),
                    systemImage: "bookmark",
                    accessibilityLabel: L10n.tr("a11y.home.highlights"),
                    accessibilityHint: L10n.tr("a11y.home.highlights.hint"),
                    action: onOpenHighlights
                )
            }

            if evaluation.state == .locked, evaluation.reason == "morning_window" {
                Section {
                    Button(L10n.tr("home.emergency_bypass"), action: onOpenEmergency)
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .accessibilityLabel(L10n.tr("a11y.home.emergency"))
                        .accessibilityHint(L10n.tr("a11y.home.emergency.hint"))
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(L10n.tr("home.title"))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: onOpenAccount) {
                    Image(systemName: "person.crop.circle")
                }
                .mgMinimumTapTarget()
                .accessibilityLabel(L10n.tr("a11y.home.account"))
                .accessibilityHint(L10n.tr("a11y.home.account.hint"))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onOpenSettings) {
                    Image(systemName: "gearshape")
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

    private func listNavButton(
        title: String,
        systemImage: String,
        accessibilityLabel: String,
        accessibilityHint: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            MGListNavigationRow(title: title, systemImage: systemImage)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(accessibilityHint)
    }

    private var sunriseHero: some View {
        VStack(alignment: .leading, spacing: 0) {
            SunriseLandscape()
                .frame(height: 128)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Label(gateTitle, systemImage: gateIcon)
                        .font(.title2.weight(.semibold))
                    Text(gateSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(L10n.tr("a11y.home.gate_status"))
                .accessibilityValue("\(gateTitle). \(gateSubtitle)")
                .accessibilityHint(L10n.tr("a11y.home.gate_status.hint"))

                if !peaceActive, evaluation.state == .locked, evaluation.reason == "morning_window" {
                    Button(action: onOpenGoal) {
                        Label(L10n.tr("home.start_goal"), systemImage: "sunrise.fill")
                            .labelStyle(.titleAndIcon)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .mgMinimumTapTarget()
                            .background(
                                MGTheme.primaryAction,
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.tr("a11y.home.start_goal"))
                    .accessibilityHint(L10n.tr("home.start_goal.hint"))
                }
            }
            .padding(MGTheme.standardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(MGTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MGTheme.cardCornerRadius, style: .continuous))
    }

    private func peaceActiveSection(until: Int64) -> some View {
        let remainingMin = max(1, Int((until - nowMs()) / 60_000))
        return Section {
            VStack(alignment: .leading, spacing: 10) {
                Label(L10n.tr("home.peace_break.title"), systemImage: "leaf.fill")
                    .font(.headline)
                    .foregroundStyle(MGTheme.accent)
                Text(L10n.tr("home.peace_break.remaining_format", remainingMin))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack {
                    Button(L10n.tr("home.peace_break.end")) {
                        performPeaceAction { appState.endPeaceSession() }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .disabled(peaceActionInFlight)
                    .mgMinimumTapTarget()
                    .accessibilityLabel(L10n.tr("a11y.home.end_peace_break"))
                    .accessibilityHint(L10n.tr("a11y.home.end_peace_break.hint"))
                    Spacer()
                    Button(L10n.tr("home.peace_break.extend")) {
                        performPeaceAction { appState.startOrExtendPeaceSession() }
                    }
                    .buttonStyle(.plain)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(MGTheme.accent)
                    .disabled(peaceActionInFlight)
                    .mgMinimumTapTarget()
                    .accessibilityLabel(L10n.tr("a11y.home.extend_peace_break"))
                    .accessibilityHint(L10n.tr("a11y.home.extend_peace_break.hint"))
                }
            }
            .padding(.vertical, 4)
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
            case .unlocked: return "lock.open.fill"
            case .inactive: return "moon.zzz.fill"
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
            return L10n.tr("home.subtitle.window_format", windowDescription)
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
                .font(.caption)
        }
        .foregroundStyle(MGTheme.accent)
        .listRowBackground(MGTheme.accent.opacity(0.12))
        .accessibilityLabel(L10n.tr("home.debug.banner"))
    }
}

private struct SunriseLandscape: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let isDark = colorScheme == .dark
        Canvas { context, size in
            let horizon = size.height * 0.76
            let sun = CGPoint(x: size.width * 0.65, y: horizon - 27)

            let halo = Path(ellipseIn: CGRect(x: sun.x - 64, y: sun.y - 64, width: 128, height: 128))
            context.fill(halo, with: .radialGradient(
                Gradient(colors: [MGTheme.accent.opacity(0.55), MGTheme.accent.opacity(0)]),
                center: sun,
                startRadius: 17,
                endRadius: 64
            ))

            let disk = Path(ellipseIn: CGRect(x: sun.x - 24, y: sun.y - 24, width: 48, height: 48))
            context.fill(disk, with: .linearGradient(
                Gradient(colors: [Color(red: 1, green: 0.92, blue: 0.70), MGTheme.accent]),
                startPoint: CGPoint(x: sun.x, y: sun.y - 24),
                endPoint: CGPoint(x: sun.x, y: sun.y + 28)
            ))

            func drawBird(x: CGFloat, y: CGFloat, span: CGFloat) {
                var wings = Path()
                wings.move(to: CGPoint(x: x - span, y: y))
                wings.addQuadCurve(
                    to: CGPoint(x: x, y: y + span * 0.55),
                    control: CGPoint(x: x - span * 0.35, y: y)
                )
                wings.addQuadCurve(
                    to: CGPoint(x: x + span, y: y),
                    control: CGPoint(x: x + span * 0.35, y: y)
                )
                context.stroke(wings, with: .color(isDark ? .white.opacity(0.8) : .brown), lineWidth: 1.5)
            }
            drawBird(x: size.width * 0.22, y: 34, span: 9)
            drawBird(x: size.width * 0.30, y: 46, span: 6)

            var distantHill = Path()
            distantHill.move(to: CGPoint(x: 0, y: horizon + 4))
            distantHill.addQuadCurve(
                to: CGPoint(x: size.width, y: horizon - 5),
                control: CGPoint(x: size.width * 0.58, y: horizon - 37)
            )
            distantHill.addLine(to: CGPoint(x: size.width, y: size.height))
            distantHill.addLine(to: CGPoint(x: 0, y: size.height))
            distantHill.closeSubpath()
            context.fill(distantHill, with: .color(
                isDark ? Color(red: 0.39, green: 0.24, blue: 0.22) : Color(red: 0.78, green: 0.48, blue: 0.38)
            ))

            var foregroundHill = Path()
            foregroundHill.move(to: CGPoint(x: 0, y: horizon - 13))
            foregroundHill.addCurve(
                to: CGPoint(x: size.width, y: horizon + 13),
                control1: CGPoint(x: size.width * 0.35, y: horizon - 24),
                control2: CGPoint(x: size.width * 0.62, y: horizon + 50)
            )
            foregroundHill.addLine(to: CGPoint(x: size.width, y: size.height))
            foregroundHill.addLine(to: CGPoint(x: 0, y: size.height))
            foregroundHill.closeSubpath()
            context.fill(foregroundHill, with: .color(
                isDark ? Color(red: 0.25, green: 0.18, blue: 0.20) : Color(red: 0.58, green: 0.34, blue: 0.32)
            ))
        }
        .background {
            LinearGradient(
                colors: isDark
                    ? [Color(red: 0.14, green: 0.13, blue: 0.19), Color(red: 0.40, green: 0.23, blue: 0.21)]
                    : [Color(red: 0.99, green: 0.91, blue: 0.80), Color(red: 0.97, green: 0.71, blue: 0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}
