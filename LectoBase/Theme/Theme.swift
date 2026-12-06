import SwiftUI
import UIKit

/// The app's design tokens, taken from the Stitch design system
/// "LectoJuego — Sistema de Diseño Neutral". This is the single source of truth for
/// colours, spacing, corner radii, borders and motion: views must use these values
/// instead of literal numbers or system colours.
///
/// Typography lives in `Typography.swift`, reusable components in `Components/`.
enum Theme {

    // MARK: - Colours

    /// Every colour has a light and a dark value and switches automatically with the
    /// system appearance. `on…` colours are for text and icons placed on top of the
    /// colour with the same name (e.g. `onPrimary` text on a `primary` background).
    enum Colors {
        // Primary: calm teal, for main actions.
        static let primary = Color(light: 0x0F6369, dark: 0x8CD2D8)
        static let onPrimary = Color(light: 0xFFFFFF, dark: 0x00363A)
        static let primaryContainer = Color(light: 0x337C82, dark: 0x337C82)
        static let onPrimaryContainer = Color(light: 0xE4FDFF, dark: 0xE4FDFF)

        // Secondary: muted slate blue, for badges and secondary information.
        static let secondary = Color(light: 0x496179, dark: 0xB0C9E5)
        static let onSecondary = Color(light: 0xFFFFFF, dark: 0x193249)
        static let secondaryContainer = Color(light: 0xC9E2FF, dark: 0x334B63)
        static let onSecondaryContainer = Color(light: 0x193249, dark: 0xA2BBD7)

        // Tertiary: honey gold, for highlights (stars, rewards).
        static let tertiary = Color(light: 0x725500, dark: 0xF0C04D)
        static let onTertiary = Color(light: 0xFFFFFF, dark: 0x3F2E00)
        static let tertiaryContainer = Color(light: 0xF5C451, dark: 0x906C00)
        static let onTertiaryContainer = Color(light: 0x251A00, dark: 0xFFF6EC)

        // Error: admin only. Children never see "error" (use `warning` instead).
        static let error = Color(light: 0xBA1A1A, dark: 0xFFB4AB)
        static let onError = Color(light: 0xFFFFFF, dark: 0x690005)
        static let errorContainer = Color(light: 0xFFDAD6, dark: 0x93000A)
        static let onErrorContainer = Color(light: 0x93000A, dark: 0xFFDAD6)

        // Success / warning: reserved for exercise feedback. Same in light and dark.
        static let success = Color(hex: 0x1E6B43)
        static let onSuccess = Color(hex: 0xFFFFFF)
        static let successContainer = Color(hex: 0xE6F4EC)
        static let onSuccessContainer = Color(hex: 0x12472B)
        static let warning = Color(hex: 0x8A5300)
        static let onWarning = Color(hex: 0xFFFFFF)
        static let warningContainer = Color(hex: 0xFFF3E0)
        static let onWarningContainer = Color(hex: 0x5C3700)

        // Background and surfaces. Surfaces go from `surfaceContainerLowest` (white
        // cards and tiles, the most raised) to `surfaceContainerHighest`.
        static let background = Color(light: 0xFFF9EF, dark: 0x15130D)
        static let onBackground = Color(light: 0x1E1B14, dark: 0xE8E2D6)
        static let surface = Color(light: 0xFFF9EF, dark: 0x15130D)
        static let surfaceDim = Color(light: 0xE0D9CE, dark: 0x15130D)
        static let surfaceBright = Color(light: 0xFFF9EF, dark: 0x3C3931)
        static let surfaceContainerLowest = Color(light: 0xFFFFFF, dark: 0x100E08)
        static let surfaceContainerLow = Color(light: 0xFAF3E7, dark: 0x1E1B14)
        static let surfaceContainer = Color(light: 0xF4EDE1, dark: 0x221F18)
        static let surfaceContainerHigh = Color(light: 0xEEE7DC, dark: 0x2C2A22)
        static let surfaceContainerHighest = Color(light: 0xE8E2D6, dark: 0x37352D)
        static let onSurface = Color(light: 0x1E1B14, dark: 0xE8E2D6)
        static let surfaceVariant = Color(light: 0xDAE4E5, dark: 0x3F4849)
        static let onSurfaceVariant = Color(light: 0x3F4849, dark: 0xBEC8C9)

        // Borders.
        static let outline = Color(light: 0x6F797A, dark: 0x899393)
        static let outlineVariant = Color(light: 0xD5CCB9, dark: 0x3F4849)

        // Inverse (e.g. snackbars/toasts).
        static let inverseSurface = Color(light: 0x333028, dark: 0xE8E2D6)
        static let inverseOnSurface = Color(light: 0xF7F0E4, dark: 0x333028)
        static let inversePrimary = Color(light: 0x8CD2D8, dark: 0x19686E)
    }

    // MARK: - Spacing

    /// Spacing on an 8pt grid (4pt half step).
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        /// Between big page sections.
        static let section: CGFloat = 48
        /// Outer margin of every screen.
        static let pageMargin: CGFloat = 24
    }

    // MARK: - Corner radius

    /// Child-facing cards, tiles and buttons use `lg`/`xl`/`full`;
    /// admin controls use the tighter `base`/`md`.
    enum Radius {
        static let sm: CGFloat = 4
        /// "DEFAULT" in the design system.
        static let base: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        /// Pills and circles. Prefer `Capsule()`/`Circle()` shapes where possible.
        static let full: CGFloat = 9999
    }

    // MARK: - Borders

    enum Border {
        /// Cards and tables.
        static let thin: CGFloat = 1
        /// Buttons, interactive cards, tiles.
        static let thick: CGFloat = 2
        /// The thicker bottom edge that makes buttons and cards look pressable.
        static let pressEdge: CGFloat = 4
        /// The bottom edge of draggable tiles in exercises.
        static let tileEdge: CGFloat = 8
    }

    // MARK: - Sizes

    enum Size {
        /// Minimum touch target in the child area.
        static let childTouchTarget: CGFloat = 56
        /// Large touch target in the child area (tiles, main actions).
        static let childTouchTargetLarge: CGFloat = 72
        /// Primary button height.
        static let buttonPrimary: CGFloat = 56
        /// Secondary button (button with icon) height.
        static let buttonSecondary: CGFloat = 52
        /// Small toolbar-style button height (e.g. "Pausa").
        static let buttonCompact: CGFloat = 48
        /// Round icon button diameter.
        static let iconButton: CGFloat = 56
    }

    // MARK: - Motion

    enum Motion {
        /// Button presses and tile snaps: 120ms ease-out.
        static let stateChange = Animation.easeOut(duration: 0.12)
        /// Sheets, cards and panels appearing: 240ms.
        static let surfaceEnter = Animation.timingCurve(0.2, 0, 0, 1, duration: 0.24)
        /// Gentle bounce-back of a tile: 280ms with a little overshoot.
        static let tileBounce = Animation.timingCurve(0.34, 1.56, 0.64, 1, duration: 0.28)

        /// The animation to use, or none when the user turned on Reduce Motion.
        /// Read `@Environment(\.accessibilityReduceMotion)` in the view and pass it in.
        static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
            reduceMotion ? nil : animation
        }
    }
}

// MARK: - Colour helpers

extension Color {
    /// A colour from a 0xRRGGBB value.
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    /// A colour that is `light` in light mode and `dark` in dark mode.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}
