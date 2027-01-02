import SwiftUI

struct OnboardingStepHeader: View {
    let steps: [String]
    let currentIndex: Int

    private var currentTitle: String {
        guard steps.indices.contains(currentIndex) else { return "" }
        return steps[currentIndex]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if currentIndex == 0 {
                SunriseLandscape(mood: .dawnLocked)
                    .frame(height: 132)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(MGTheme.hairline, lineWidth: 1)
                    )
                    .accessibilityHidden(true)
            }

            HStack {
                Text("Step \(currentIndex + 1) of \(steps.count) · \(currentTitle)")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(0.8)
                    .foregroundStyle(MGTheme.inkSecondary)
                Spacer()
            }

            // Sleek segmented dawn progress bar
            HStack(spacing: 5) {
                ForEach(0..<steps.count, id: \.self) { index in
                    Capsule()
                        .fill(
                            index <= currentIndex
                                ? (index == currentIndex ? MGTheme.accent : MGTheme.primaryAction)
                                : MGTheme.hairline
                        )
                        .frame(height: 4)
                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: currentIndex)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.tr("a11y.onboarding.header"))
            .accessibilityValue(L10n.tr("a11y.onboarding.step_format", currentIndex + 1, steps.count))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }
}

struct OnboardingSimulatorBanner: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "iphone.gen3")
                .foregroundStyle(MGTheme.accent)
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(MGTheme.inkSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MGTheme.dawnTint)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct OnboardingSectionTitle: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(MGTheme.editorialHeroFont)
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(MGTheme.inkSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
