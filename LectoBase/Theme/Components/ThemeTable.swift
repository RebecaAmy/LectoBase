import SwiftUI

// Table from the design system ("Table" component), for admin screens.
//
//   ThemeTable {
//       HStack { Text("Ficha"); Spacer(); Text("Resultado") }      // header row
//   } rows: {
//       ForEach(items) { item in
//           HStack { Text(item.name); Spacer(); Text(item.score) }
//               .themeTableRow(isSelected: item == selected)
//       }
//   }

/// A bordered table: a cream header row, then rows separated by thin lines.
/// Each row is a view you build (usually an `HStack`); the table pads it.
struct ThemeTable<Header: View, Rows: View>: View {
    @ViewBuilder let header: Header
    @ViewBuilder let rows: Rows

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.lg)
        VStack(spacing: 0) {
            header
                .themeFont(.labelMd)
                .foregroundStyle(Theme.Colors.onSurfaceVariant)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.Colors.surfaceContainerLow)
            divider
            Group(subviews: rows) { subviews in
                ForEach(subviews.indices, id: \.self) { index in
                    if index > 0 { divider }
                    subviews[index]
                        .themeFont(.bodyMd)
                        .foregroundStyle(Theme.Colors.onSurface)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(subviews[index].containerValues.themeTableRowSelected
                                    ? Theme.Colors.surfaceContainerLow : .clear)
                }
            }
        }
        .background(Theme.Colors.surfaceContainerLowest)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Theme.Colors.outlineVariant, lineWidth: Theme.Border.thin))
    }

    private var divider: some View {
        Rectangle().fill(Theme.Colors.outlineVariant).frame(height: Theme.Border.thin)
    }
}

extension ContainerValues {
    @Entry var themeTableRowSelected = false
}

extension View {
    /// Highlights a selected table row (cream background across the whole row).
    func themeTableRow(isSelected: Bool) -> some View {
        containerValue(\.themeTableRowSelected, isSelected)
    }
}
