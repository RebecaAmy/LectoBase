import XCTest
import UIKit
@testable import LectoBase

final class ThemeTests: XCTestCase {
    func testBundledFontsAreRegistered() {
        for name in FontName.all {
            XCTAssertNotNil(UIFont(name: name, size: 16), "\(name) is not registered (check UIAppFonts)")
        }
    }

    func testFontsHaveSpanishCharacters() {
        let spanish = "áéíóúüñÁÉÍÓÚÜÑ¿¡«»"
        for name in FontName.all {
            let font = UIFont(name: name, size: 16)! as CTFont
            let chars = Array(spanish.utf16)
            var glyphs = [CGGlyph](repeating: 0, count: chars.count)
            XCTAssertTrue(CTFontGetGlyphsForCharacters(font, chars, &glyphs, chars.count),
                          "\(name) is missing Spanish characters")
        }
    }

    func testEveryTextStyleUsesABundledFont() {
        for style in ThemeTextStyle.all {
            XCTAssertTrue(FontName.all.contains(style.fontName))
            XCTAssertGreaterThanOrEqual(style.lineHeight, style.size)
        }
    }

    func testColoursFollowLightAndDarkMode() {
        let color = UIColor(Theme.Colors.primary)
        let light = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let dark = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        XCTAssertEqual(hex(light), 0x0F6369)
        XCTAssertEqual(hex(dark), 0x8CD2D8)
    }

    func testFixedColoursAreTheSameInBothModes() {
        let color = UIColor(Theme.Colors.success)
        let light = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let dark = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        XCTAssertEqual(hex(light), 0x1E6B43)
        XCTAssertEqual(hex(dark), 0x1E6B43)
    }

    private func hex(_ color: UIColor) -> UInt32 {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (UInt32((r * 255).rounded()) << 16) | (UInt32((g * 255).rounded()) << 8) | UInt32((b * 255).rounded())
    }
}
