import XCTest
@testable import LectoBase

final class SmokeTests: XCTestCase {
    func testDevelopmentRegionIsSpanish() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "CFBundleDevelopmentRegion") as? String, "es")
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "CFBundleLocalizations") as? [String], ["es"])
    }
}
