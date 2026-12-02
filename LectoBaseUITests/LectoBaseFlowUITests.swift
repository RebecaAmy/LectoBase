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
        place(word.map(String.init))
    }

    /// Drags the pool tile labelled `pieces[i]` into slot i.
    func place(_ pieces: [String]) {
        for (i, piece) in pieces.enumerated() {
            let slot = app.descendants(matching: .any)["slot-\(i)"].firstMatch
            let candidates = app.descendants(matching: .any).matching(identifier: "tile").matching(NSPredicate(format: "label == %@", piece))
            // the pool tile is the one below the slots
            let tile = candidates.allElementsBoundByIndex.first { $0.frame.minY > slot.frame.maxY + 20 }
            XCTAssertNotNil(tile, "no pool tile \(piece); tiles: \(candidates.count)")
            guard let tile else { return }
            tile.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                .press(forDuration: 0.05, thenDragTo: slot.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)))
        }
    }

    /// From a fresh launch: PIN, one patient, back in Paciente mode on their skill cards.
    func openSkills(first: String, configure: () -> Void = {}) {
        enterPIN("1234"); enterPIN("1234")
        enterAdmin()
        app.buttons["Nuevo paciente"].tap()
        let fields = app.textFields
        fields["Nombre"].tap(); fields["Nombre"].typeText(first)
        fields["Apellido"].tap(); fields["Apellido"].typeText("Test")
        fields["Edad"].tap(); fields["Edad"].typeText("7")
        configure()
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.staticTexts["\(first) Test"].waitForExistence(timeout: 3))
        app.segmentedControls.buttons["Paciente"].tap()
        app.staticTexts[first].tap()
        XCTAssertTrue(app.staticTexts["Hola, \(first)"].waitForExistence(timeout: 3))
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
        XCTAssertEqual(app.staticTexts.matching(identifier: "Próximamente").count, 2)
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

    func testSettings() {
        enterPIN("1234"); enterPIN("1234")
        enterAdmin()
        createPatient(first: "Sara", last: "Ruiz", age: "6")
        app.buttons["Ajustes"].tap()
        XCTAssertTrue(app.staticTexts["Palabras por sesión: 10"].waitForExistence(timeout: 3))

        // Add a word (normalised to uppercase) and reject a duplicate.
        app.buttons["Lista de palabras (2)"].tap()
        app.buttons["Añadir palabra"].tap()
        app.textFields["Palabra"].tap(); app.textFields["Palabra"].typeText("camión")
        app.textFields["Toca y elige un emoji"].tap(); app.textFields["Toca y elige un emoji"].typeText("🚚")
        shot("11-nueva-palabra")
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.staticTexts["CAMIÓN"].waitForExistence(timeout: 2))
        app.buttons["Añadir palabra"].tap()
        app.textFields["Palabra"].tap(); app.textFields["Palabra"].typeText("sol")
        app.textFields["Toca y elige un emoji"].tap(); app.textFields["Toca y elige un emoji"].typeText("🌞")
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.staticTexts["Esa palabra ya está en la lista."].waitForExistence(timeout: 2))
        app.buttons["Cancelar"].tap()
        shot("12-lista-palabras")
        app.navigationBars.buttons.firstMatch.tap()

        // Words per session.
        XCTAssertTrue(app.staticTexts["Lista de palabras (3)"].waitForExistence(timeout: 2) || app.buttons["Lista de palabras (3)"].exists)
        let stepper = app.steppers.firstMatch
        for _ in 0..<9 { stepper.buttons.element(boundBy: 0).tap() }
        XCTAssertTrue(app.staticTexts["Palabras por sesión: 1"].waitForExistence(timeout: 2))

        // Change PIN.
        app.buttons["Cambiar PIN"].tap()
        enterPIN("1111")
        XCTAssertTrue(app.staticTexts["PIN incorrecto"].waitForExistence(timeout: 2))
        enterPIN("1234"); enterPIN("5678"); enterPIN("5678")
        XCTAssertFalse(app.staticTexts["Repite el PIN nuevo"].waitForExistence(timeout: 1))

        // Export opens the share sheet.
        app.buttons["Exportar copia"].tap()
        let sheetTitle = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'LectoBase-copia'")).firstMatch
        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 5), "share sheet with the backup file")
        shot("13-exportar")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.05)).tap()
        sleep(1)
        if sheetTitle.exists { app.swipeDown(velocity: .fast) }
        shot("14-ajustes")

        // A session now has 1 word; the new PIN unlocks Admin.
        app.navigationBars.buttons.firstMatch.tap()
        app.segmentedControls.buttons["Paciente"].tap()
        app.staticTexts["Sara"].tap()
        app.buttons["skill-ordenaLetras"].tap()
        XCTAssertTrue(app.staticTexts["Palabra 1 de 1"].waitForExistence(timeout: 3))
        app.buttons["Salir"].tap(); app.alerts.buttons["Salir"].tap()
        XCTAssertTrue(app.staticTexts["Hola, Sara"].waitForExistence(timeout: 3))
        sleep(1)
        app.navigationBars.buttons.firstMatch.tap()
        app.segmentedControls.buttons["Admin"].tap()
        enterPIN("1234")
        XCTAssertTrue(app.staticTexts["PIN incorrecto"].waitForExistence(timeout: 2))
        enterPIN("5678")
        XCTAssertTrue(app.buttons["Nuevo paciente"].waitForExistence(timeout: 2))
    }

    func testSentenceEditor() {
        enterPIN("1234"); enterPIN("1234")
        enterAdmin()
        app.buttons["Ajustes"].tap()
        XCTAssertTrue(app.staticTexts["Frases por sesión: 10"].waitForExistence(timeout: 3))
        app.buttons["Lista de frases (1)"].tap()
        XCTAssertTrue(app.staticTexts["el sol sale."].waitForExistence(timeout: 2))

        app.buttons["Añadir frase"].tap()
        app.textFields["Frase"].tap(); app.textFields["Frase"].typeText("El Gato  Duerme .")
        app.textFields["Toca y elige de 1 a 4 emojis"].tap(); app.textFields["Toca y elige de 1 a 4 emojis"].typeText("🐱😴")
        app.segmentedControls.buttons["2"].tap()
        shot("21-nueva-frase")
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.staticTexts["el gato duerme."].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["Nivel 2 (1)"].exists || app.staticTexts["NIVEL 2 (1)"].exists)

        app.buttons["Añadir frase"].tap()
        app.textFields["Frase"].tap(); app.textFields["Frase"].typeText("el gato duerme.")
        app.textFields["Toca y elige de 1 a 4 emojis"].tap(); app.textFields["Toca y elige de 1 a 4 emojis"].typeText("🐈")
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.staticTexts["Esa frase ya está en la lista."].waitForExistence(timeout: 2))
        app.buttons["Cancelar"].tap()
        shot("22-lista-frases")
        sleep(1)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Lista de frases (2)"].waitForExistence(timeout: 2) || app.buttons["Lista de frases (2)"].exists)
    }

    func testSentenceGame() {
        openSkills(first: "Pablo")
        app.buttons["skill-ordenarPalabras"].tap()
        XCTAssertTrue(app.staticTexts["Frase 1 de 1"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.descendants(matching: .any).matching(identifier: "tile").matching(NSPredicate(format: "label == '.'")).firstMatch.exists,
                       "punctuation is off by default")
        shot("23-frase")
        place(["el", "sol", "sale"])
        shot("24-frase-colocada")
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(1)
        shot("24b-frase-horizontal")
        XCUIDevice.shared.orientation = .portrait
        sleep(1)
        app.buttons["Pista"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["hint-emoji"].waitForExistence(timeout: 2))
        shot("25-pista-frase")
        app.buttons["Cerrar"].tap()
        app.buttons["Continuar"].tap()
        XCTAssertTrue(app.staticTexts["1 de 1 correctas"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["0 de 1 correctas sin pista"].exists)
        XCTAssertTrue(app.staticTexts["Frases con pista:"].exists)
        XCTAssertTrue(app.staticTexts["el sol sale"].exists)
    }

    func testEmptyLevelShowsMessage() {
        openSkills(first: "Nora") {
            let increment = self.app.steppers.firstMatch.buttons.element(boundBy: 1)
            for _ in 0..<4 { increment.tap() }
            XCTAssertTrue(self.app.staticTexts["Nivel de frases: 5"].exists)
        }
        app.buttons["skill-ordenarPalabras"].tap()
        XCTAssertTrue(app.alerts["No hay frases del nivel 5. Añade frases en Admin."].waitForExistence(timeout: 3))
        shot("26-nivel-vacio")
        app.alerts.buttons["Aceptar"].tap()
        XCTAssertFalse(app.staticTexts["Frase 1 de 1"].exists)
    }

    func testPunctuationOnAndProgress() {
        openSkills(first: "Leo") {
            let toggle = self.app.switches["Puntuación en las frases"]
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
            XCTAssertEqual(toggle.value as? String, "1")
        }
        app.buttons["skill-ordenarPalabras"].tap()
        XCTAssertTrue(app.staticTexts["Frase 1 de 1"].waitForExistence(timeout: 3))
        place(["el", "sol", "sale", "."])
        shot("27-frase-puntuacion")
        app.buttons["Continuar"].tap()
        XCTAssertTrue(app.staticTexts["1 de 1 correctas"].waitForExistence(timeout: 3))
        app.buttons["Volver"].tap()
        XCTAssertTrue(app.staticTexts["Hola, Leo"].waitForExistence(timeout: 3))
        sleep(1)
        app.navigationBars.buttons.firstMatch.tap()
        enterAdmin()
        app.staticTexts["Leo Test"].tap()
        let row = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'nivel 1 · con puntuación'")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        shot("28-progreso-frases")
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Nivel 1'")).firstMatch.exists,
                      "level mark in the chart")
    }

    func testNoWordsShowsMessage() {
        enterPIN("1234"); enterPIN("1234")
        enterAdmin()
        createPatient(first: "Leo", last: "Mar", age: "8")
        app.buttons["Ajustes"].tap()
        app.buttons["Lista de palabras (2)"].tap()
        for _ in 0..<2 {
            app.cells.firstMatch.swipeLeft()
            XCTAssertTrue(app.buttons["Eliminar"].waitForExistence(timeout: 2))
            app.buttons["Eliminar"].tap()
        }
        XCTAssertTrue(app.staticTexts["No hay palabras. Añade alguna para poder jugar."].waitForExistence(timeout: 2))
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        app.segmentedControls.buttons["Paciente"].tap()
        app.staticTexts["Leo"].tap()
        app.buttons["skill-ordenaLetras"].tap()
        XCTAssertTrue(app.staticTexts["Añade palabras en Admin para jugar."].waitForExistence(timeout: 2))
    }

    /// Leaving the app must close every Admin sheet and alert, not just pushed screens.
    func testBackgroundClosesAdminSheetsAndAlerts() {
        enterPIN("1234"); enterPIN("1234")
        enterAdmin()
        createPatient(first: "Nora", last: "Sanz", age: "5")
        XCTAssertTrue(app.staticTexts["Nora Sanz"].waitForExistence(timeout: 3))

        // Edit form open → background → reopen.
        app.staticTexts["Nora Sanz"].press(forDuration: 1.2)
        app.buttons["Editar"].tap()
        XCTAssertTrue(app.textFields["Apellido"].waitForExistence(timeout: 2))
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.staticTexts["Nora"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.textFields["Apellido"].exists, "edit form still open in Paciente mode")

        // Delete alert open → background → reopen.
        enterAdmin()
        app.staticTexts["Nora Sanz"].press(forDuration: 1.2)
        app.buttons["Eliminar"].tap()
        XCTAssertTrue(app.alerts.firstMatch.waitForExistence(timeout: 2))
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.staticTexts["Nora"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.alerts.firstMatch.exists, "delete alert still open in Paciente mode")

        // New-patient form open → background → reopen.
        enterAdmin()
        app.buttons["Nuevo paciente"].tap()
        XCTAssertTrue(app.textFields["Apellido"].waitForExistence(timeout: 2))
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.staticTexts["Nora"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.textFields["Apellido"].exists, "new-patient form still open in Paciente mode")
    }
}
