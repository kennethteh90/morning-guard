import Foundation
import MorningGuardCore

/// Deep-link style scenes for `-MGScreenshotMode` guide captures (`-MGGuideScene <name>`).
@MainActor
enum ScreenshotGuideScene {
    static func nameFromLaunchArguments() -> String? {
        guard MGDebugFlags.screenshotMode else { return nil }
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-MGGuideScene"), index + 1 < args.count else {
            return nil
        }
        return args[index + 1].lowercased()
    }

    static func applyIfNeeded(
        scene: String?,
        settingsStore: SettingsStore,
        highlightStore: BibleHighlightStore
    ) {
        guard MGDebugFlags.screenshotMode else { return }
        switch scene {
        case "onboarding":
            ScreenshotDemoSeeder.forcedOnboardingStep = 0
            settingsStore.updateUserSettings { settings in
                var copy = settings
                copy.onboardingCompleted = false
                return copy
            }
        case "focus":
            ScreenshotDemoSeeder.forcedOnboardingStep = 5
            settingsStore.updateUserSettings { settings in
                var copy = settings
                copy.onboardingCompleted = false
                return copy
            }
        case "apps":
            ScreenshotDemoSeeder.forcedOnboardingStep = 3
            settingsStore.updateUserSettings { settings in
                var copy = settings
                copy.onboardingCompleted = false
                return copy
            }
        case "home_unlocked":
            ScreenshotDemoSeeder.forcedOnboardingStep = nil
            ScreenshotDemoSeeder.seedIfNeeded(settingsStore: settingsStore, highlightStore: highlightStore)
            let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
            settingsStore.updateGoalProgress { store in
                var copy = store
                if var progress = copy.progress {
                    progress.completedAtEpochMs = nowMs
                    progress.onScreenSeconds = 65
                    copy.progress = progress
                }
                return copy
            }
        case "home_inactive":
            ScreenshotDemoSeeder.forcedOnboardingStep = nil
            ScreenshotDemoSeeder.seedIfNeeded(settingsStore: settingsStore, highlightStore: highlightStore)
            settingsStore.updateUserSettings { settings in
                var copy = settings
                let cal = Calendar.current
                let hour = cal.component(.hour, from: Date())
                // Set window 8 hours away so gate is inactive/twilight
                let start = (hour + 8) % 24
                let end = (start + 2) % 24
                copy.morningWindow = MorningWindow(startHour: start, startMinute: 0, endHour: end, endMinute: 0)
                return copy
            }
        case "goal_focus":
            ScreenshotDemoSeeder.forcedOnboardingStep = nil
            ScreenshotDemoSeeder.seedIfNeeded(settingsStore: settingsStore, highlightStore: highlightStore)
            settingsStore.updateUserSettings { settings in
                var copy = settings
                copy.morningGoal = MorningGoalConfig(type: .timedFocus, focusMinutes: 10)
                return copy
            }
            settingsStore.updateGoalProgress { store in
                var copy = store
                if var progress = copy.progress {
                    progress.config = MorningGoalConfig(type: .timedFocus, focusMinutes: 10)
                    progress.onScreenSeconds = 215
                    progress.completedAtEpochMs = nil
                    copy.progress = progress
                }
                return copy
            }
        case "settings", "goal", "home", "stats", "highlights", nil:
            ScreenshotDemoSeeder.forcedOnboardingStep = nil
            ScreenshotDemoSeeder.seedIfNeeded(settingsStore: settingsStore, highlightStore: highlightStore)
        default:
            ScreenshotDemoSeeder.seedIfNeeded(settingsStore: settingsStore, highlightStore: highlightStore)
        }
    }
}
