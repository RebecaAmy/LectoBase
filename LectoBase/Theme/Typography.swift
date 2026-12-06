import SwiftUI
import UIKit

/// The design system's text styles. Use them with `.themeFont(.headlineMd)`,
/// which sets the font, letter spacing and line height together.
///
/// - Red Hat Display: display, headline and title-lg (big, open letters for reading).
/// - Commissioner: everything else in the interface (titles, body, labels).
/// - Source Code Pro: counters and phonetic notation.
///
/// Sizes grow with the user's Dynamic Type setting.
struct ThemeTextStyle: Sendable {
    let fontName: String
    let size: CGFloat
    let lineHeight: CGFloat
    /// Letter spacing in points.
    let tracking: CGFloat
    /// The system style this one scales like with Dynamic Type.
    let scalesLike: Font.TextStyle

    var font: Font {
        .custom(fontName, size: size, relativeTo: scalesLike)
    }

    /// Extra space between lines so the line height matches the design.
    var lineSpacing: CGFloat {
        guard let uiFont = UIFont(name: fontName, size: size) else { return 0 }
        return max(0, lineHeight - uiFont.lineHeight)
    }
}

extension ThemeTextStyle {
    static let displayLg = ThemeTextStyle(fontName: FontName.redHatBold, size: 44, lineHeight: 52, tracking: -0.5, scalesLike: .largeTitle)
    static let displayLgCompact = ThemeTextStyle(fontName: FontName.redHatBold, size: 32, lineHeight: 40, tracking: -0.25, scalesLike: .largeTitle)
    static let headlineLg = ThemeTextStyle(fontName: FontName.redHatBold, size: 32, lineHeight: 40, tracking: -0.25, scalesLike: .title)
    static let headlineMd = ThemeTextStyle(fontName: FontName.redHatSemiBold, size: 24, lineHeight: 32, tracking: 0, scalesLike: .title2)
    static let titleLg = ThemeTextStyle(fontName: FontName.redHatSemiBold, size: 20, lineHeight: 28, tracking: 0, scalesLike: .title3)
    static let titleMd = ThemeTextStyle(fontName: FontName.commissionerSemiBold, size: 16, lineHeight: 24, tracking: 0.1, scalesLike: .headline)
    static let bodyLg = ThemeTextStyle(fontName: FontName.commissionerRegular, size: 18, lineHeight: 26, tracking: 0, scalesLike: .body)
    static let bodyMd = ThemeTextStyle(fontName: FontName.commissionerRegular, size: 15, lineHeight: 22, tracking: 0.1, scalesLike: .subheadline)
    static let labelLg = ThemeTextStyle(fontName: FontName.commissionerSemiBold, size: 16, lineHeight: 20, tracking: 0.1, scalesLike: .callout)
    static let labelMd = ThemeTextStyle(fontName: FontName.commissionerSemiBold, size: 13, lineHeight: 18, tracking: 0.2, scalesLike: .footnote)
    static let labelSm = ThemeTextStyle(fontName: FontName.commissionerSemiBold, size: 11, lineHeight: 16, tracking: 0.3, scalesLike: .caption)
    static let monoLg = ThemeTextStyle(fontName: FontName.sourceCodeSemiBold, size: 24, lineHeight: 32, tracking: 0.5, scalesLike: .title2)

    static let all: [ThemeTextStyle] = [
        .displayLg, .displayLgCompact, .headlineLg, .headlineMd, .titleLg, .titleMd,
        .bodyLg, .bodyMd, .labelLg, .labelMd, .labelSm, .monoLg,
    ]
}

/// PostScript names of the bundled fonts (files in Resources/Fonts, listed in
/// `UIAppFonts` in project.yml).
enum FontName {
    static let redHatSemiBold = "RedHatDisplay-SemiBold"
    static let redHatBold = "RedHatDisplay-Bold"
    static let commissionerRegular = "Commissioner-Regular"
    static let commissionerSemiBold = "Commissioner-SemiBold"
    static let sourceCodeSemiBold = "SourceCodePro-SemiBold"

    static let all = [redHatSemiBold, redHatBold, commissionerRegular, commissionerSemiBold, sourceCodeSemiBold]
}

extension Font {
    /// The font of a theme text style, for places that only take a `Font`.
    /// Prefer `.themeFont(_:)` on views, which also applies spacing.
    static func theme(_ style: ThemeTextStyle) -> Font { style.font }
}

extension View {
    /// Applies a theme text style: font, letter spacing and line height.
    func themeFont(_ style: ThemeTextStyle) -> some View {
        font(style.font)
            .tracking(style.tracking)
            .lineSpacing(style.lineSpacing)
    }
}
