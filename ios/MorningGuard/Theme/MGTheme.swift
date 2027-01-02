import SwiftUI
import UIKit

enum MGTheme {
    // MARK: - Adaptive Brand Palette (Morning Sanctuary: Warm Linen + Deep Forest Pine + Golden Dawn)

    static let accent = Color(
        light: UIColor(red: 0.84, green: 0.45, blue: 0.13, alpha: 1.0),
        dark: UIColor(red: 0.96, green: 0.65, blue: 0.32, alpha: 1.0)
    )

    static let primaryAction = Color(
        light: UIColor(red: 0.11, green: 0.26, blue: 0.20, alpha: 1.0), // Deep Forest Pine #1B4332
        dark: UIColor(red: 0.19, green: 0.45, blue: 0.35, alpha: 1.0)   // Luminous Pine #307359
    )

    /// High-contrast forest foreground for icons, labels, and badges on tinted or dark surfaces.
    static let forestText = Color(
        light: UIColor(red: 0.11, green: 0.26, blue: 0.20, alpha: 1.0), // #1B4332
        dark: UIColor(red: 0.62, green: 0.88, blue: 0.76, alpha: 1.0)   // Luminous Sage Mint #9FE0C2
    )

    static let primaryActionPressed = Color(
        light: UIColor(red: 0.08, green: 0.20, blue: 0.15, alpha: 1.0),
        dark: UIColor(red: 0.15, green: 0.36, blue: 0.28, alpha: 1.0)
    )

    static let background = Color(
        light: UIColor(red: 0.973, green: 0.957, blue: 0.929, alpha: 1.0), // Warm Linen #F8F4ED
        dark: UIColor(red: 0.071, green: 0.067, blue: 0.063, alpha: 1.0)   // Warm Obsidian #121110
    )

    static let surface = Color(
        light: UIColor(red: 1.0, green: 0.996, blue: 0.988, alpha: 1.0),   // Warm Ivory #FFFEFC
        dark: UIColor(red: 0.118, green: 0.110, blue: 0.102, alpha: 1.0)   // Warm Charcoal #1E1C1A
    )

    static let surfaceSubtle = Color(
        light: UIColor(red: 0.945, green: 0.922, blue: 0.882, alpha: 1.0), // Soft Sand #F1EBE1
        dark: UIColor(red: 0.165, green: 0.153, blue: 0.141, alpha: 1.0)
    )

    static let hairline = Color(
        light: UIColor(red: 0.18, green: 0.14, blue: 0.10, alpha: 0.09),
        dark: UIColor(red: 1.0, green: 0.95, blue: 0.88, alpha: 0.10)
    )

    static let forestTint = Color(
        light: UIColor(red: 0.89, green: 0.94, blue: 0.91, alpha: 1.0),
        dark: UIColor(red: 0.13, green: 0.24, blue: 0.19, alpha: 1.0)
    )

    static let dawnTint = Color(
        light: UIColor(red: 0.99, green: 0.94, blue: 0.87, alpha: 1.0),
        dark: UIColor(red: 0.23, green: 0.16, blue: 0.11, alpha: 1.0)
    )

    static let inkSecondary = Color(
        light: UIColor(red: 0.36, green: 0.33, blue: 0.29, alpha: 1.0),
        dark: UIColor(red: 0.72, green: 0.68, blue: 0.63, alpha: 1.0)
    )

    static let error = Color(.systemRed)
    static let errorBackground = Color(.systemRed).opacity(0.12)
    static let warning = Color(.systemOrange)
    static let warningBackground = Color(.systemOrange).opacity(0.12)
    static let destructive = Color(.systemRed)
    static let destructiveBackground = Color(.systemRed).opacity(0.12)
    /// Text/icon on filled accent or primary action backgrounds.
    static let onAccent = Color.white
    static let disabledControl = Color(
        light: UIColor(red: 0.82, green: 0.80, blue: 0.77, alpha: 1.0),
        dark: UIColor(red: 0.24, green: 0.23, blue: 0.22, alpha: 1.0)
    )

    // MARK: - Editorial Typography

    static let editorialHeroFont = Font.system(.largeTitle, design: .serif).weight(.bold)
    static let editorialTitleFont = Font.system(.title2, design: .serif).weight(.semibold)
    static let editorialSectionFont = Font.system(.title3, design: .serif).weight(.semibold)
    static let titleFont = Font.system(.title2, design: .serif).weight(.semibold)
    static let bodyFont = Font.body
    static let captionFont = Font.subheadline
    static let metricFont = Font.system(.title2, design: .serif).weight(.bold).monospacedDigit()

    static let standardPadding: CGFloat = 20
    static let cardCornerRadius: CGFloat = 20
}

extension Color {
    init(light: UIColor, dark: UIColor) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
    }
}

struct MGCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    var padding: CGFloat = MGTheme.standardPadding
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MGTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MGTheme.cardCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: MGTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(MGTheme.hairline, lineWidth: 1)
            )
            .shadow(
                color: colorScheme == .dark ? .clear : Color.black.opacity(0.045),
                radius: 14,
                x: 0,
                y: 6
            )
    }
}

/// Tactile primary button style with gentle spring compression.
struct MGPrimaryButtonStyle: ButtonStyle {
    var backgroundColor: Color = MGTheme.primaryAction
    var foregroundColor: Color = MGTheme.onAccent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                configuration.isPressed ? backgroundColor.opacity(0.88) : backgroundColor,
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

/// Standard Settings-style row with optional subtitle, badge, and warm icon medallion.
struct MGListNavigationRow: View {
    let title: String
    let systemImage: String
    var subtitle: String? = nil
    var badge: String? = nil
    var iconTint: Color = MGTheme.accent
    var iconBackground: Color = MGTheme.dawnTint

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(iconBackground)
                    .frame(width: 36, height: 36)
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(iconTint)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(MGTheme.inkSecondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 8)

            if let badge, !badge.isEmpty {
                Text(badge)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(MGTheme.forestText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(MGTheme.forestTint, in: Capsule())
            }

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Accessibility

enum MGAccessibility {
    static let minTapDimension: CGFloat = 44
}

extension View {
    /// Ensures a tappable control meets the 44×44 pt minimum.
    func mgMinimumTapTarget(alignment: Alignment = .center) -> some View {
        frame(minWidth: MGAccessibility.minTapDimension, minHeight: MGAccessibility.minTapDimension, alignment: alignment)
            .contentShape(Rectangle())
    }

    /// Keeps layouts usable through the largest Dynamic Type sizes without unbounded growth on hero metrics.
    func mgReadableDynamicType() -> some View {
        dynamicTypeSize(.xSmall ... .accessibility3)
    }
}

/// Full-width primary action cell inside an inset grouped list section.
struct MGListPrimaryActionLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.body.weight(.semibold))
            .foregroundStyle(MGTheme.onAccent)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 4)
    }
}
