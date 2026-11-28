import XCTest
@testable import LectoBase

@MainActor
final class AppModeModelTests: XCTestCase {
    func makeModel(pin: String? = "4821") throws -> AppModeModel {
        let store = InMemoryPINStore()
        if let pin { try store.setPIN(pin) }
        return AppModeModel(pinStore: store)
    }

    func testStartsInPaciente() throws {
        XCTAssertEqual(try makeModel().mode, .paciente)
    }

    func testWrongPINStaysPaciente() throws {
        let m = try makeModel()
        XCTAssertFalse(m.requestAdmin(pin: "0000"))
        XCTAssertEqual(m.mode, .paciente)
    }

    func testCorrectPINEntersAdmin() throws {
        let m = try makeModel()
        XCTAssertTrue(m.requestAdmin(pin: "4821"))
        XCTAssertEqual(m.mode, .admin)
        m.switchToPaciente()
        XCTAssertEqual(m.mode, .paciente)
    }

    func testBackgroundReturnsToPaciente() throws {
        let m = try makeModel()
        _ = m.requestAdmin(pin: "4821")
        m.appMovedToBackground()
        XCTAssertEqual(m.mode, .paciente)
    }

    func testNeedsSetupWhenNoPIN() throws {
        let m = try makeModel(pin: nil)
        XCTAssertTrue(m.needsPINSetup)
        try m.createPIN("1357")
        XCTAssertFalse(m.needsPINSetup)
        XCTAssertEqual(m.mode, .paciente)
        XCTAssertTrue(m.requestAdmin(pin: "1357"))
    }

    func testChangePINRequiresCurrentPIN() throws {
        let m = try makeModel()
        XCTAssertFalse(m.isCurrentPIN("0000"))
        XCTAssertTrue(m.isCurrentPIN("4821"))
        try m.changePIN(to: "2468")
        m.switchToPaciente()
        XCTAssertFalse(m.requestAdmin(pin: "4821"))
        XCTAssertTrue(m.requestAdmin(pin: "2468"))
        XCTAssertThrowsError(try m.changePIN(to: "12"))
        XCTAssertTrue(m.isCurrentPIN("2468"), "a rejected new PIN keeps the old one")
    }
}
