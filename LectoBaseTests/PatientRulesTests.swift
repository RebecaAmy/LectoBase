import XCTest
@testable import LectoBase

final class PatientRulesTests: XCTestCase {
    func draft(_ first: String = "Lucía", _ last: String = "Pérez", age: String = "7") -> PatientDraft {
        var d = PatientDraft()
        d.firstName = first; d.lastName = last; d.ageText = age
        return d
    }

    func error(_ d: PatientDraft, others: [String] = []) -> PatientFormError? {
        if case .failure(let e) = PatientRules.validate(d, otherDisplayNames: others) { return e }
        return nil
    }

    func testDisplayNameFollowsFirstName() {
        var d = draft()
        XCTAssertEqual(d.displayName, "Lucía")
        d.firstName = "Mateo"
        XCTAssertEqual(d.displayName, "Mateo")
        d.displayName = "Mateo G."
        XCTAssertTrue(d.displayNameEdited)
        d.firstName = "Mat"
        XCTAssertEqual(d.displayName, "Mateo G.")
    }

    func testClashIgnoresCaseAndAccents() {
        XCTAssertEqual(error(draft("lucia", "Gil"), others: ["Lucía"]), .displayNameTaken)
        XCTAssertTrue(PatientFormError.displayNameTaken.message.contains("nombre visible"))
    }

    func testEditedDisplayNameAllowed() throws {
        var d = draft("Lucía", "Gil")
        d.displayName = "Lucía G."
        let ok = try PatientRules.validate(d, otherDisplayNames: ["Lucía"]).get()
        XCTAssertEqual(ok.display, "Lucía G.")
    }

    func testMissingFields() {
        XCTAssertEqual(error(draft("  ", "Pérez")), .firstNameMissing)
        XCTAssertEqual(error(draft("Lucía", "")), .lastNameMissing)
        var d = draft(); d.displayName = "  "
        XCTAssertEqual(error(d), .displayNameMissing)
    }

    func testAgeInvalid() {
        for bad in ["", "0", "siete", "121", "7.5", "-3"] {
            XCTAssertEqual(error(draft(age: bad)), .ageInvalid, bad)
        }
    }

    func testTrims() throws {
        let ok = try PatientRules.validate(draft(" Lucía ", " Pérez ", age: " 7 "), otherDisplayNames: []).get()
        XCTAssertEqual(ok.first, "Lucía"); XCTAssertEqual(ok.last, "Pérez"); XCTAssertEqual(ok.age, 7)
        XCTAssertEqual(ok.display, "Lucía")
    }
}
