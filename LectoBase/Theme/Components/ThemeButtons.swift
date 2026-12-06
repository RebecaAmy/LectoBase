import SwiftUI

// Buttons from the design system ("Button" component).
//
//   Button("Comprobar") { … }.buttonStyle(.themePrimary)
//   Button("Ayuda", systemImage: "lightbulb") { … }.buttonStyle(.themeSecondary)
//   Button("Escuchar", systemImage: "speaker.wave.2") { … }.buttonStyle(.themeIcon)
//       .labelStyle(.iconOnly)

/// Main action ("button-primary"): teal, 56pt tall, with a pressable bottom edge.
struct ThemePrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .themeFont(.labelLg)
            .foregroundStyle(isEnabled ? Theme.Colors.onPrimary : Theme.Colors.onSurfaceVariant)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.buttonPrimary - Theme.Border.pressEdge)
            .padding(.bottom, isEnabled ? Theme.Border.pressEdge : 0)
            .frame(minHeight: Theme.Size.buttonPrimary)
            .background {
                if isEnabled {
                    PressableSurface(radius: Theme.Radius.xl,
                                     fill: Theme.Colors.primary,
                                     border: Theme.Colors.onPrimaryContainer,
                                     borderWidth: 0,
                                     edge: Theme.Border.pressEdge)
                } else {
                    RoundedRectangle(cornerRadius: Theme.Radius.xl)
                        .fill(Theme.Colors.surfaceContainerHighest)
                }
            }
            .opacity(isEnabled ? (pressed ? 0.95 : 1) : 0.6)
            .offset(y: pressed ? 2 : 0)
            .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.xl))
            .animation(Theme.Motion.stateChange, value: pressed)
    }
}

/// Secondary action, usually with an icon ("button-with-icon"): white, bordered, 52pt.
/// Use `compact: true` for the smaller 48pt toolbar version ("Pausa").
struct ThemeSecondaryButtonStyle: ButtonStyle {
    var compact = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.xl)
        configuration.label
            .themeFont(compact ? .labelMd : .labelLg)
            .foregroundStyle(Theme.Colors.onSurface)
            .padding(.horizontal, compact ? Theme.Spacing.md : 20)
            .frame(minHeight: compact ? Theme.Size.buttonCompact : Theme.Size.buttonSecondary)
            .background(shape.fill(configuration.isPressed
                                   ? Theme.Colors.surfaceContainerLow
                                   : Theme.Colors.surfaceContainerLowest))
            .overlay(shape.strokeBorder(Theme.Colors.outlineVariant, lineWidth: Theme.Border.thick))
            .opacity(isEnabled ? 1 : 0.6)
            .contentShape(shape)
            .animation(Theme.Motion.stateChange, value: configuration.isPressed)
    }
}

/// Round 56pt icon button ("button-icon"). `filled: true` is the teal version used
/// for the "listen to the instruction" button in exercises.
struct ThemeIconButtonStyle: ButtonStyle {
    var filled = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .labelStyle(.iconOnly)
            .font(.system(size: 26, weight: .medium))
            .foregroundStyle(filled ? Theme.Colors.onPrimary : Theme.Colors.primary)
            .frame(width: Theme.Size.iconButton, height: Theme.Size.iconButton)
            .background(Circle().fill(filled
                                      ? Theme.Colors.primary
                                      : (pressed ? Theme.Colors.surfaceContainerLow : Theme.Colors.surfaceContainerLowest)))
            .overlay {
                if !filled {
                    Circle().strokeBorder(Theme.Colors.outlineVariant, lineWidth: Theme.Border.thick)
                }
            }
            .opacity(isEnabled ? (filled && pressed ? 0.9 : 1) : 0.6)
            .contentShape(Circle())
            .animation(Theme.Motion.stateChange, value: pressed)
    }
}

extension ButtonStyle where Self == ThemePrimaryButtonStyle {
    static var themePrimary: ThemePrimaryButtonStyle { .init() }
}

extension ButtonStyle where Self == ThemeSecondaryButtonStyle {
    static var themeSecondary: ThemeSecondaryButtonStyle { .init() }
    static var themeSecondaryCompact: ThemeSecondaryButtonStyle { .init(compact: true) }
}

extension ButtonStyle where Self == ThemeIconButtonStyle {
    static var themeIcon: ThemeIconButtonStyle { .init() }
    static var themeIconFilled: ThemeIconButtonStyle { .init(filled: true) }
}

/// A rounded surface with a border and a thicker bottom edge, so it looks like a
/// physical key you can press. Used by buttons, interactive cards and tiles.
struct PressableSurface: View {
    let radius: CGFloat
    let fill: Color
    let border: Color
    var borderWidth: CGFloat = Theme.Border.thick
    var edge: CGFloat = Theme.Border.pressEdge

    var body: some View {
        RoundedRectangle(cornerRadius: radius)
            .fill(border)
            .overlay {
                RoundedRectangle(cornerRadius: max(0, radius - borderWidth))
                    .fill(fill)
                    .padding(EdgeInsets(top: borderWidth, leading: borderWidth,
                                        bottom: edge, trailing: borderWidth))
            }
    }
}
