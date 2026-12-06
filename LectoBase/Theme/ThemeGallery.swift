#if DEBUG
import SwiftUI

/// Every theme token and component on one screen, for checking the theme in Xcode's
/// canvas (light and dark previews below). Not part of the app.
struct ThemeGallery: View {
    /// Off for snapshots: `ImageRenderer` can't draw inside a `ScrollView`.
    var scrolls = true

    var body: some View {
        Group {
            if scrolls { ScrollView { content } } else { content }
        }
        .background(Theme.Colors.background)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            section("Colores") { colors }
            section("Tipografía") { typography }
            section("Botones") { buttons }
            section("Tarjetas") { cards }
            section("Insignias") { badges }
            section("Tabla") { table }
        }
        .padding(Theme.Spacing.pageMargin)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(title).themeFont(.headlineMd).foregroundStyle(Theme.Colors.onSurface)
            content()
        }
    }

    private var colors: some View {
        let swatches: [(String, Color)] = [
            ("primary", Theme.Colors.primary), ("primaryContainer", Theme.Colors.primaryContainer),
            ("secondary", Theme.Colors.secondary), ("secondaryContainer", Theme.Colors.secondaryContainer),
            ("tertiary", Theme.Colors.tertiary), ("tertiaryContainer", Theme.Colors.tertiaryContainer),
            ("success", Theme.Colors.success), ("successContainer", Theme.Colors.successContainer),
            ("warning", Theme.Colors.warning), ("warningContainer", Theme.Colors.warningContainer),
            ("error", Theme.Colors.error), ("errorContainer", Theme.Colors.errorContainer),
            ("surface", Theme.Colors.surface), ("surfaceContainerLowest", Theme.Colors.surfaceContainerLowest),
            ("surfaceContainerLow", Theme.Colors.surfaceContainerLow), ("surfaceContainer", Theme.Colors.surfaceContainer),
            ("surfaceContainerHigh", Theme.Colors.surfaceContainerHigh), ("surfaceContainerHighest", Theme.Colors.surfaceContainerHighest),
            ("outline", Theme.Colors.outline), ("outlineVariant", Theme.Colors.outlineVariant),
        ]
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)],
                         spacing: Theme.Spacing.md) {
            ForEach(swatches, id: \.0) { name, color in
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    RoundedRectangle(cornerRadius: Theme.Radius.md)
                        .fill(color)
                        .frame(height: 56)
                        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.md)
                            .strokeBorder(Theme.Colors.outlineVariant, lineWidth: Theme.Border.thin))
                    Text(name).themeFont(.labelSm).foregroundStyle(Theme.Colors.onSurfaceVariant)
                }
            }
        }
    }

    private var typography: some View {
        let styles: [(String, ThemeTextStyle)] = [
            ("display-lg", .displayLg), ("headline-lg", .headlineLg), ("headline-md", .headlineMd),
            ("title-lg", .titleLg), ("title-md", .titleMd), ("body-lg", .bodyLg), ("body-md", .bodyMd),
            ("label-lg", .labelLg), ("label-md", .labelMd), ("label-sm", .labelSm), ("mono-lg", .monoLg),
        ]
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(styles, id: \.0) { name, style in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
                    Text(name).themeFont(.labelSm).foregroundStyle(Theme.Colors.onSurfaceVariant)
                        .frame(width: 90, alignment: .leading)
                    Text("¿Pequeña cigüeña? ¡Sí!").themeFont(style).foregroundStyle(Theme.Colors.onSurface)
                }
            }
        }
    }

    private var buttons: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                Button("Comprobar", systemImage: "checkmark") {}.buttonStyle(.themePrimary)
                Button("Comprobar") {}.buttonStyle(.themePrimary).disabled(true)
            }
            HStack(spacing: Theme.Spacing.md) {
                Button("Ayuda", systemImage: "lightbulb") {}.buttonStyle(.themeSecondary)
                Button("Pausa", systemImage: "pause") {}.buttonStyle(.themeSecondaryCompact)
                Button("Escuchar instrucción", systemImage: "speaker.wave.2") {}.buttonStyle(.themeIcon)
                Button("Escuchar instrucción", systemImage: "speaker.wave.2") {}.buttonStyle(.themeIconFilled)
            }
        }
    }

    private var cards: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Nivel 1 · Inicial").themeFont(.titleLg).foregroundStyle(Theme.Colors.onSurface)
                Text("12 de 24 fichas completadas.").themeFont(.bodyMd).foregroundStyle(Theme.Colors.onSurfaceVariant)
            }
            .frame(width: 260, alignment: .leading)
            .themeCard()

            Button {} label: {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Sílabas desordenadas").themeFont(.titleLg).foregroundStyle(Theme.Colors.onSurface)
                    Text("Toca para empezar el ejercicio.").themeFont(.bodyMd).foregroundStyle(Theme.Colors.onSurfaceVariant)
                }
                .frame(width: 260, alignment: .leading)
            }
            .buttonStyle(.themeCard)
        }
    }

    private var badges: some View {
        HStack(spacing: Theme.Spacing.md) {
            NumericBadge(count: 3)
            ThemeBadge("Nivel 1")
            ThemeBadge("3 / 8", kind: .neutral)
            ThemeBadge("Completado", kind: .success)
            ThemeBadge("En curso", kind: .warning)
            DotBadge()
        }
    }

    private var table: some View {
        ThemeTable {
            HStack { Text("Ficha"); Spacer(); Text("Resultado") }
        } rows: {
            HStack { Text("1 · Sílabas desordenadas"); Spacer(); Text("7 / 8") }
            HStack { Text("2 · Letras desordenadas"); Spacer(); Text("5 / 8") }
                .themeTableRow(isSelected: true)
            HStack { Text("3 · Cuenta y separa las sílabas"); Spacer(); Text("8 / 8") }
        }
        .frame(maxWidth: 560)
    }
}

#Preview("Claro") { ThemeGallery() }
#Preview("Oscuro") { ThemeGallery().preferredColorScheme(.dark) }
#endif
