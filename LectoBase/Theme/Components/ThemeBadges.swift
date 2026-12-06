import SwiftUI

// Badges from the design system ("Badge" component).
//
//   ThemeBadge("Nivel 1")                       // badge-status
//   ThemeBadge("Completado", kind: .success)    // badge-success
//   ThemeBadge("En curso", kind: .warning)      // badge-warning
//   NumericBadge(count: 3)                      // badge-numeric
//   DotBadge()                                  // badge-dot

/// A pill-shaped label for a status or category.
struct ThemeBadge: View {
    enum Kind {
        /// Slate blue: levels, categories ("Nivel 1").
        case secondary
        /// Teal: highlighted information.
        case primary
        /// Cream: neutral counters ("3 / 8").
        case neutral
        /// Green: done ("Completado").
        case success
        /// Amber: in progress or needs attention ("En curso").
        case warning
    }

    let text: String
    var kind: Kind = .secondary
    var systemImage: String?

    init(_ text: String, kind: Kind = .secondary, systemImage: String? = nil) {
        self.text = text
        self.kind = kind
        self.systemImage = systemImage
    }

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage { Image(systemName: systemImage) }
            Text(text)
        }
        .themeFont(.labelMd)
        .monospacedDigit()
        .foregroundStyle(colors.foreground)
        .padding(.horizontal, 12)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Capsule().fill(colors.background))
    }

    private var colors: (background: Color, foreground: Color) {
        switch kind {
        case .secondary: (Theme.Colors.secondaryContainer, Theme.Colors.onSecondaryContainer)
        case .primary: (Theme.Colors.primaryContainer, Theme.Colors.onPrimaryContainer)
        case .neutral: (Theme.Colors.surfaceContainer, Theme.Colors.onSurface)
        case .success: (Theme.Colors.successContainer, Theme.Colors.onSuccessContainer)
        case .warning: (Theme.Colors.warningContainer, Theme.Colors.onWarningContainer)
        }
    }
}

/// A small teal counter (e.g. pending items).
struct NumericBadge: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .themeFont(.labelSm)
            .monospacedDigit()
            .foregroundStyle(Theme.Colors.onPrimary)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minWidth: 24, minHeight: 24)
            .background(Capsule().fill(Theme.Colors.primary))
    }
}

/// A small teal dot meaning "something new".
struct DotBadge: View {
    var body: some View {
        Circle()
            .fill(Theme.Colors.primary)
            .frame(width: 10, height: 10)
            .accessibilityLabel("Nueva actividad")
    }
}
