import XCTest

/// End-to-end flow on a throwaway database (`-uitest`).
@MainActor
final class LectoBaseFlowUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest"]
        XCUIDevice.shared.orientation = .portrait
        app.launch()
    }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    func enterPIN(_ pin: String) {
        for digit in pin { app.buttons[String(digit)].firstMatch.tap() }
    }

    func createPatient(first: String, last: String, age: String) {
        app.buttons["Nuevo paciente"].tap()
        let fields = app.textFields
        fields["Nombre"].tap(); fields["Nombre"].typeText(first)
        fields["Apellido"].tap(); fields["Apellido"].typeText(last)
        fields["Edad"].tap(); fields["Edad"].typeText(age)
        app.buttons["Guardar"].tap()
    }

    func enterAdmin() {
        app.segmentedControls.buttons["Admin"].tap()
        XCTAssertTrue(app.staticTexts["Introduce el PIN"].waitForExistence(timeout: 3))
        enterPIN("1234")
    }

    /// Drags pool tiles into the slots to spell `word` (or a prefix of it).
    func spell(_ word: String) {
        for (i, letter) in word.enumerated() {
            let slot = app.descendants(matching: .any)["slot-\(i)"].firstMatch
            let candidates = app.descendants(matching: .any).matching(identifier: "tile").matching(NSPredicate(format: "label == %@", String(letter)))
            // the pool tile is the one below the slots row
            let tile = candidates.allElementsBoundByIndex.first { $0.frame.minY > slot.frame.maxY + 20 }
            XCTAssertNotNil(tile, "no pool tile \(letter); tiles: \(candidates.count)")
            guard let tile else { return }
            tile.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                .press(forDuration: 0.05, thenDragTo: slot.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)))
        }
    }

    func currentWord() -> String {
        let letters = Set(app.descendants(matching: .any).matching(identifier: "tile").allElementsBoundByIndex.map(\.label))
        return letters.contains("S") ? "SOL" : "PAN"
    }

    func testFullFlow() {
        // First launch: create the PIN (with one mismatch).
        XCTAssertTrue(app.staticTexts["Crea un PIN de 4 cifras"].waitForExistence(timeout: 5))
        shot("01-crear-pin")
        enterPIN("1234"); enterPIN("9999")
        XCTAssertTrue(app.staticTexts["Los PIN no coinciden."].waitForExistence(timeout: 2))
        enterPIN("1234"); enterPIN("1234")

        // Home, Paciente mode, no patients yet.
        XCTAssertTrue(app.staticTexts["Todavía no hay pacientes."].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Nuevo paciente"].exists)

        // Wrong PIN keeps Paciente mode.
        app.segmentedControls.buttons["Admin"].tap()
        enterPIN("0000")
        XCTAssertTrue(app.staticTexts["PIN incorrecto"].waitForExistence(timeout: 2))
        app.buttons["Cancelar"].tap()
        XCTAssertFalse(app.buttons["Nuevo paciente"].exists)

        enterAdmin()
        XCTAssertTrue(app.buttons["Nuevo paciente"].waitForExistence(timeout: 3))
        createPatient(first: "Lucía", last: "Pérez", age: "7")
        createPatient(first: "Lucia", last: "Gil", age: "9")
        XCTAssertTrue(app.staticTexts["Ese nombre visible ya lo usa otro paciente. Cámbialo, por ejemplo «Lucía P.»."].waitForExistence(timeout: 2))
        shot("02-nombre-visible-repetido")
        let display = app.textFields["Nombre visible"]
        display.tap()
        display.press(forDuration: 1.0)
        if app.menuItems["Seleccionar todo"].waitForExistence(timeout: 1) { app.menuItems["Seleccionar todo"].tap() }
        display.typeText(XCUIKeyboardKey.delete.rawValue)
        display.typeText("Lucía G.")
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.staticTexts["Lucía Pérez"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Lucia Gil"].exists)
        shot("03-admin-lista")

        // Paciente mode shows only display names.
        app.segmentedControls.buttons["Paciente"].tap()
        XCTAssertTrue(app.staticTexts["Lucía G."].waitForExistence(timeout: 2))
        XCTAssertFalse(app.staticTexts["Lucía Pérez"].exists)
        shot("04-paciente-lista")

        // Skill cards.
        app.staticTexts["Lucía"].tap()
        XCTAssertTrue(app.staticTexts["Hola, Lucía"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.staticTexts.matching(identifier: "Próximamente").count, 3)
        shot("05-tarjetas")
        app.buttons["skill-ordenaLetras"].tap()

        // Word 1: solved without hint.
        XCTAssertTrue(app.staticTexts["Palabra 1 de 2"].waitForExistence(timeout: 3))
        shot("06-juego-inicio")
        let first = currentWord()
        spell(first)
        shot("07-juego-palabra-colocada")
        app.buttons["Continuar"].tap()

        // Word 2: hint used, then solved.
        XCTAssertTrue(app.staticTexts["Palabra 2 de 2"].waitForExistence(timeout: 2))
        let second = currentWord()
        app.buttons["Pista"].tap()
        XCTAssertTrue(app.staticTexts["hint-emoji"].waitForExistence(timeout: 2))
        shot("08-pista")
        app.buttons["Cerrar"].tap()
        spell(second)
        app.buttons["Continuar"].tap()

        // Summary.
        XCTAssertTrue(app.staticTexts["2 de 2 correctas"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["1 de 2 correctas sin pista"].exists)
        XCTAssertTrue(app.staticTexts[second].exists)
        shot("09-resumen")
        app.buttons["Volver"].tap()
        XCTAssertTrue(app.staticTexts["Hola, Lucía"].waitForExistence(timeout: 2))

        // A second session, skipping both words.
        app.buttons["skill-ordenaLetras"].tap()
        XCTAssertTrue(app.staticTexts["Palabra 1 de 2"].waitForExistence(timeout: 3))
        app.buttons["Continuar"].tap()
        app.buttons["Continuar"].tap()
        XCTAssertTrue(app.staticTexts["0 de 2 correctas"].waitForExistence(timeout: 3))
        app.buttons["Volver"].tap()

        // Progress in Admin.
        app.navigationBars.buttons.firstMatch.tap()
        enterAdmin()
        app.staticTexts["Lucía Pérez"].tap()
        XCTAssertTrue(app.staticTexts["2 de 2 correctas · 1 sin pista"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["0 de 2 correctas · 0 sin pista"].exists)
        XCTAssertEqual(app.staticTexts.matching(identifier: "Sin datos todavía").count, 3)
        shot("10-progreso")

        // Leaving the app locks Admin and returns to the patient list.
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.staticTexts["Lucía G."].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["Lucía Pérez"].exists)
    }

    func testExitWithoutSavingAndIncompleteWord() {
        enterPIN("1234"); enterPIN("1234")
        enterAdmin()
        createPatient(first: "Mateo", last: "Gil", age: "9")
        app.segmentedControls.buttons["Paciente"].tap()
        app.staticTexts["Mateo"].tap()
        app.buttons["skill-ordenaLetras"].tap()
        XCTAssertTrue(app.staticTexts["Palabra 1 de 2"].waitForExistence(timeout: 3))

        // Quitting asks first and offers to keep playing.
        app.buttons["Salir"].tap()
        XCTAssertTrue(app.staticTexts["¿Salir del ejercicio? No se guardará."].waitForExistence(timeout: 2))
        app.buttons["Seguir jugando"].tap()
        XCTAssertTrue(app.staticTexts["Palabra 1 de 2"].exists)

        // Unfinished and wrong words both count as incorrect.
        let word = currentWord()
        spell(String(word.prefix(2)))
        app.buttons["Continuar"].tap()
        app.buttons["Continuar"].tap()
        XCTAssertTrue(app.staticTexts["0 de 2 correctas"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["No se usó ninguna pista."].exists)
    }
}
