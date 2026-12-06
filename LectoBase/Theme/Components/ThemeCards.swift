import SwiftUI

// Cards from the design system ("Card" component).
//
//   VStack { … }.themeCard()                      // card-elevated
//   VStack { … }.themeCard(.action)               // card-action (admin, denser)
//   NavigationLink(value: …) { … }
//       .buttonStyle(.themeCard)                  // card-interactive (tappable)

enum ThemeCardKind {
    /// White card with a thin border, large radius. For information blocks.
    case elevated
    /// Admin card with tighter radius and padding, usually with a footer action.
    case action
}

extension View {
    /// Places the content on a theme card. The content is padded.
    func themeCard(_ kind: ThemeCardKind = .elevated) -> some View {
        let radius = kind == .elevated ? Theme.Radius.xl : Theme.Radius.lg
        let shape = RoundedRectangle(cornerRadius: radius)
        return padding(kind == .elevated ? Theme.Spacing.lg : 20)
            .background(shape.fill(Theme.Colors.surfaceContainerLowest))
            .overlay(shape.strokeBorder(Theme.Colors.outlineVariant, lineWidth: Theme.Border.thin))
    }
}

/// A tappable card ("card-interactive"): bordered, with a pressable bottom edge;
/// the border turns teal while pressed or when `isSelected`.
struct ThemeCardButtonStyle: ButtonStyle {
    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        let highlighted = isSelected || configuration.isPressed
        configuration.label
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.lg + Theme.Border.pressEdge - Theme.Border.thick)
            .background(PressableSurface(radius: Theme.Radius.xl,
                                         fill: Theme.Colors.surfaceContainerLowest,
                                         border: highlighted ? Theme.Colors.primary : Theme.Colors.outlineVariant))
            .offset(y: configuration.isPressed ? 2 : 0)
            .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.xl))
            .animation(Theme.Motion.stateChange, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == ThemeCardButtonStyle {
    static var themeCard: ThemeCardButtonStyle { .init() }
    static func themeCard(isSelected: Bool) -> ThemeCardButtonStyle { .init(isSelected: isSelected) }
}
