# Ordenar las palabras Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make *Ordenar las palabras* playable: sentences with levels and emoji hints, per-patient level and punctuation switch, sentence editor, progress with level marks, backup v2. All of this sits on a shared ordering core that the letters game also uses.

**Architecture:**
- The letters game's `LetterPuzzle` / `LetterGameRound` become a generic `OrderPuzzle` / `GameRound` over string pieces. A `PuzzleItem` says what the pieces are: the letters of a word, or the words and punctuation of a sentence.
- One game screen, `OrderGameView`, takes a `GameKind` (`.letters` / `.sentences`) for its labels and tile layout.
- New SwiftData model `Sentence`. The new fields on `Patient`, `ExerciseSession` and `AppSettings` all have defaults, so updating from v1 uses lightweight migration, and a migration test proves it.

**Tech Stack:** Swift 6, SwiftUI, SwiftData, Swift Charts, XCTest/XCUITest, XcodeGen (`xcodegen generate` after adding files).

**Spec:** `docs/superpowers/specs/2026-12-02-ordenar-palabras-design.md` (builds on `docs/superpowers/specs/2026-11-28-lectobase-ipad-app-design.md`)

**Test commands:**
- All tests: `xcodegen generate && xcodebuild test -project LectoBase.xcodeproj -scheme LectoBase -destination 'platform=iOS Simulator,name=iPad (A16)' 2>&1 | tail -30`
- One unit test class: add `-only-testing:LectoBaseTests/<Class>`.
- One UI test: add `-only-testing:LectoBaseUITests/LectoBaseFlowUITests/<test>`.

## Global Constraints

- Every visible string is Spanish (Spain). No English.
- **No right/wrong feedback in either game.** No colour, sound, shake or snap-back that depends on correctness. Continuar is always enabled.
- **Sentences are lowercase everywhere**, including the first word. Accents and ñ are kept.
- Punctuation pieces are exactly `¿ ? ¡ ! . ,`.
- Levels are 1–5. Patient default: level 1, punctuation **off**.
- "Frases por sesión": default 10, range 1–50.
- Sentence editor:
  - 2–12 words.
  - Letters `a–z ñ á é í ó ú ü`, plus spaces and the punctuation marks.
  - 1–4 emojis and nothing else.
  - No duplicate text.
- Updating from v1 must keep every patient, session and word.
- The letters game behaves exactly as before. Its existing unit tests and the five UI tests keep passing, with only mechanical renames.
- iPadOS 18+, no third-party code, iPad only.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **A sentence with a repeated word** ("el niño y el perro") must count as correct with the two "el" pieces swapped. Tested in Task 1.
2. **Punctuation off, but the sentence text contains punctuation:** no punctuation tiles or slots appear, and the sentence counts as correct without them. Tested in Task 2.
3. **A patient whose level has no sentences** sees the Spanish message, not a crash or an empty game. `GameRound` must never be built with zero items. Tested in Task 4 (picker) and Task 9 (UI).
4. **Editing a sentence typed with odd spacing** ("¿ El  perro duerme ?") is stored canonically ("¿el perro duerme?"), and a re-typed duplicate is rejected. Tested in Task 2.
5. **A v1 backup imported after the update** gets level 1, punctuation off and the starter sentences. A backup from a newer version shows "Actualiza la app" even when its structure doesn't decode. Tested in Task 5.

---

### Task 1: Generic ordering core (refactor, no behaviour change)

**Files:**
- Create: `LectoBase/Logic/OrderPuzzle.swift` (replaces `LetterPuzzle.swift`, which is deleted)
- Create: `LectoBase/Logic/GameRound.swift` (replaces `LetterGameRound.swift`, which is deleted)
- Modify: `LectoBase/Features/LetterGame/LetterGameView.swift`, `LectoBase/Features/Skills/SkillCardsView.swift`, `LectoBase/Logic/SessionRecorder.swift`: renames only
- Rename tests: `LetterPuzzleTests` → `OrderPuzzleTests`, `LetterGameRoundTests` → `GameRoundTests`. Update `TestSupport.swift`.

**Interfaces (Produces):**
```swift
struct PuzzleTile: Identifiable, Hashable, Sendable { let id: Int; let text: String }

enum PuzzleKind: Sendable { case letters, sentence }

struct PuzzleItem: Hashable, Sendable {
    let kind: PuzzleKind
    let pieces: [String]      // the answer, in order
    let emoji: String         // hint: one emoji (word) or 1–4 emojis (sentence)
    static func word(_ entry: WordEntry) -> PuzzleItem      // pieces = letters of entry.text
    /// Pieces joined for display and history: "" for letters; for sentences, see SentenceRules.join (Task 2).
    func join(_ pieces: [String]) -> String
    var text: String { join(pieces) }
}

struct OrderPuzzle: Sendable {
    let item: PuzzleItem
    private(set) var tiles: [PuzzleTile]
    private(set) var slots: [Int?]
    init<G: RandomNumberGenerator>(item: PuzzleItem, rng: inout G)
    var poolTiles: [PuzzleTile]
    func tile(inSlot: Int) -> PuzzleTile?
    mutating func place(tileID: Int, inSlot: Int)
    mutating func removeTile(fromSlot: Int)
    var placedPieces: [String]   // "_" for an empty slot
    var placedText: String       // item.join(placedPieces)
    var isCorrect: Bool          // no empty slot && placedPieces == item.pieces
}

struct SessionSummary { total, correct, correctWithoutHint; let hinted: [String] }  // was hintedWords

struct GameRound: Sendable {
    init<G: RandomNumberGenerator>(items: [PuzzleItem], rng: inout G)   // precondition(!items.isEmpty)
    // count, isFinished, current: OrderPuzzle, currentIndex, hintUsedForCurrent,
    // useHint(), place, removeTile, continueToNext(), results: [WordResult], summary
}
```
- Scrambling: same as today, over pieces: reshuffle while the order equals `pieces`, when there are at least 2 distinct pieces.
- `WordResult` is unchanged. `word = item.text`, `emoji = item.emoji`, `placed = placedText`.
- `PuzzleItem.join` for `.sentence` may call a stub that joins with spaces. Task 2 replaces it.

- [ ] **Step 1:** Rename the test files and classes. Port every test to the new API (`OrderPuzzle(item: .word(WordEntry(text: "CASA", emoji: "🏠")), rng:)`, `tiles.map(\.text)`, `GameRound(items:)`, `summary.hinted`). Update `TestSupport.fill(_:)` to match on `tile.text == String(letter)`. Assertions stay the same.
- [ ] **Step 2:** Run the unit tests. Expected: they fail to compile (types don't exist yet).
- [ ] **Step 3:** Implement `OrderPuzzle.swift` and `GameRound.swift` as specified above. Delete the old files. Rename usages in the three app files. Run `xcodegen generate`.
- [ ] **Step 4:** Add a test to `OrderPuzzleTests`:
  ```swift
  func testRepeatedPiecesAreInterchangeable() {
      let item = PuzzleItem(kind: .sentence, pieces: ["el", "niño", "y", "el", "perro"], emoji: "👦🐶")
      var rng = SeededRNG(seed: 3); var p = OrderPuzzle(item: item, rng: &rng)
      let els = p.tiles.filter { $0.text == "el" }
      // place the second "el" first, the first "el" in slot 3
      p.place(tileID: els[1].id, inSlot: 0); p.place(tileID: els[0].id, inSlot: 3)
      for (slot, word) in [(1, "niño"), (2, "y"), (4, "perro")] { p.place(tileID: p.poolTiles.first { $0.text == word }!.id, inSlot: slot) }
      XCTAssertTrue(p.isCorrect)
  }
  ```
  Make `PuzzleItem`'s memberwise init available to tests (internal).
- [ ] **Step 5:** Run all tests, including UI tests. Expected: all pass (58 unit + new one, 5 UI).
- [ ] **Step 6:** Commit `refactor: generalise the letters game into an ordering core`.

### Task 2: Sentence rules (pieces, canonical text, validation)

**Files:**
- Create: `LectoBase/Logic/SentenceRules.swift`
- Test: `LectoBaseTests/SentenceRulesTests.swift`
- Modify: `LectoBase/Logic/OrderPuzzle.swift` (`PuzzleItem.sentence`, `.sentence` join)

**Interfaces (Produces):**
```swift
struct SentenceEntry: Hashable, Sendable { let text: String; let emojis: String; let level: Int }

enum SentenceValidationError: Error, Equatable {
    case wordCount, invalidCharacters, emojisMissing, emojisInvalid, duplicate
    var message: String
}

enum SentenceRules {
    static let punctuation: Set<String> = ["¿", "?", "¡", "!", ".", ","]
    static let wordRange = 2...12
    static let emojiRange = 1...4
    static let levels = 1...5
    static func pieces(of text: String) -> [String]     // words and punctuation, in order
    static func join(_ pieces: [String]) -> String      // no space after ¿ ¡, none before ? ! . ,
    static func normalize(_ text: String) -> String     // join(pieces(of: lowercased es_ES, NFC))
    static func normalizeEmojis(_ s: String) -> String  // whitespace removed
    static func validate(text: String, emojis: String, existing: [String])
        -> Result<(text: String, emojis: String), SentenceValidationError>
}
extension PuzzleItem { static func sentence(_ entry: SentenceEntry, punctuation: Bool) -> PuzzleItem }
```
Error messages (exact):
- wordCount: "La frase debe tener entre 2 y 12 palabras."
- invalidCharacters: "Usa solo letras, espacios y los signos ¿ ? ¡ ! . ,"
- emojisMissing: "Elige al menos un emoji."
- emojisInvalid: "Usa de 1 a 4 emojis, sin otros caracteres."
- duplicate: "Esa frase ya está en la lista."

- [ ] **Step 1: Write the failing tests** in `SentenceRulesTests`:
  - `pieces(of: "¿el perro duerme?") == ["¿","el","perro","duerme","?"]`; `pieces(of: "el niño come, bebe.") == ["el","niño","come",",","bebe","."]`
  - `normalize("  ¿ El  Perro duerme ? ") == "¿el perro duerme?"`; `normalize("ÁRBOL ñu") == "árbol ñu"`
  - `join(["¡","qué","sol","!"]) == "¡qué sol!"`; `join(["el","_","come","."]) == "el _ come."`
  - validate: `"sol"` → `.wordCount`; 13 words → `.wordCount`; `"el niño 3"` → `.invalidCharacters`; `"el niño; come"` → `.invalidCharacters`; emojis `""` → `.emojisMissing`; `"👦a"` and 5 emojis → `.emojisInvalid`; `"👦 🥪"` → ok with emojis `"👦🥪"`; text `"El niño come."` with existing `["el niño come."]` → `.duplicate`; success returns the normalized text.
  - Word count ignores punctuation: `"¿sí?"` → `.wordCount`.
  - `PuzzleItem.sentence(SentenceEntry(text: "¿el perro duerme?", emojis: "🐶😴", level: 2), punctuation: false).pieces == ["el","perro","duerme"]`, and with `true` it has 5 pieces. `.text` is `"el perro duerme"` / `"¿el perro duerme?"`.
- [ ] **Step 2:** Run `-only-testing:LectoBaseTests/SentenceRulesTests`. Expected: compile failure.
- [ ] **Step 3:** Implement. Emoji check: each `Character` after `normalizeEmojis` passes `WordRules.isSingleEmoji(String(c))`.
- [ ] **Step 4:** Run. Expected: pass.
- [ ] **Step 5:** Commit `feat: add sentence rules and sentence puzzle items`.

### Task 3: Data model, migration and seeding

**Files:**
- Create: `LectoBase/Model/Sentence.swift`, `LectoBase/Data/StarterSentences.swift`
- Modify: `Patient.swift`, `ExerciseSession.swift`, `AppSettings.swift`, `ModelContainerFactory.swift`, `Seeder.swift`, `LectoBase/App/LectoBaseApp.swift` (UI-test sentences)
- Test: `LectoBaseTests/MigrationTests.swift`, `SeederTests.swift`, `ModelTests.swift`

**Interfaces (Produces):**
```swift
@Model final class Sentence { var id: UUID; var text: String; var emojis: String; var level: Int; var createdAt: Date
    init(id: UUID = UUID(), text: String, emojis: String, level: Int, createdAt: Date = .now)
    var entry: SentenceEntry }
// Patient:          var sentenceLevel: Int = 1; var sentencePunctuation: Bool = false
// ExerciseSession:  var level: Int? = nil; var punctuation: Bool? = nil   (init gains level:punctuation: with nil defaults)
// AppSettings:      var sentencesPerSession: Int = 10; var didSeedSentences: Bool = false; static let defaultSentencesPerSession = 10
// ModelContainerFactory.schema adds Sentence.self; make(inMemory: Bool = false, url: URL? = nil)
enum StarterSentences { static let all: [SentenceEntry] }   // ≈8 per level, 5 levels
```
- [ ] **Step 1: Write the failing migration test.** `MigrationTests.testV1StoreOpensWithAllData`:
  - Declare `enum V1Schema: VersionedSchema` in the test file, with `versionIdentifier` 1.0.0 and a frozen copy of the four v1 `@Model` classes exactly as at commit `59d1224` (`git show 59d1224:LectoBase/Model/<File>.swift`). `WordResult` and `Skill` are shared.
  - Create a store at a temp URL with `ModelContainer(for: Schema(versionedSchema: V1Schema.self), configurations: ModelConfiguration(url: url))`, insert 1 patient with 2 sessions, 2 words and settings (`wordsPerSession = 7`, `didSeedWords = true`), then save and release it.
  - Open it with `ModelContainerFactory.make(url: url)`.
  - Assert counts `[1, 2, 2]`, `wordsPerSession == 7`, patient `sentenceLevel == 1`, `sentencePunctuation == false`, sessions' `level == nil`, `sentencesPerSession == 10`.
- [ ] **Step 2: Write the failing seeder tests** in `SeederTests`:
  - A fresh store gets `StarterSentences.all.count` sentences and `didSeedSentences == true`.
  - A store with `didSeedWords = true`, `didSeedSentences = false` and 3 words gets sentences, and its words stay at 3.
  - Seeding twice doesn't duplicate.
  - Deleted sentences don't come back.
- [ ] **Step 3: Write the starter-list test** in `ModelTests.testStarterSentencesAreValid`:
  - Every entry passes `SentenceRules.validate` against the others.
  - Every level 1–5 has ≥ 6 entries.
  - Level 1 entries have exactly 3 words and level 2 exactly 4. Level 3 entries have 5–6 words.
  - At least one `¿…?` and one sentence containing "no" in levels ≥ 2.
- [ ] **Step 4:** Run these tests. Expected: compile failure.
- [ ] **Step 5:** Implement the models, factory `url:` parameter, Seeder (sentences seeded on `didSeedSentences`, independent of words), and `StarterSentences`.
  - Write the starter sentences in lowercase canonical form, each with final punctuation.
  - Follow the therapist's progression: level 1 S+V+C in 3 words ("el niño come."); level 2 four words, including negatives and questions; level 3 5–6 words including S+V+place and S+V+O+C; level 4 with complements and adjectives and two actions; level 5 connectors, pronouns and subordinates ("cuando llueve, me pongo las botas.").
  - In `LectoBaseApp`, the `-uitest` setup also replaces sentences with exactly one level-1 sentence, `SentenceEntry(text: "el sol sale.", emojis: "☀️⬆️", level: 1)`.
- [ ] **Step 6:** Run. If the migration test fails because lightweight migration isn't enough:
  - Add `LectoBase/Model/Schemas.swift` with `SchemaV1` (frozen v1 models), `SchemaV2` (current models) and `LectoBaseMigrationPlan` with a lightweight stage V1→V2.
  - Pass `migrationPlan:` in the factory.
  - Run again. Expected: pass.
- [ ] **Step 7:** Run all unit tests. Expected: pass.
- [ ] **Step 8:** Commit `feat: add sentences, patient sentence settings and starter sentences`.

### Task 4: Recording and progress for any skill

**Files:**
- Modify: `LectoBase/Logic/SessionRecorder.swift`, `LectoBase/Logic/ProgressSeries.swift`, `LectoBase/Logic/WordPicker.swift`
- Test: `SessionRecorderTests.swift`, `ProgressSeriesTests.swift`, `WordPickerTests.swift`

**Interfaces (Produces):**
```swift
SessionRecorder.save(round: GameRound, skill: Skill, patient: Patient, level: Int? = nil,
                     punctuation: Bool? = nil, date: Date, in: ModelContext) throws -> ExerciseSession
struct LevelMark: Equatable { let date: Date; let level: Int }
ProgressSeries.levelMarks(for: Skill, sessions: [ExerciseSession]) -> [LevelMark]
WordPicker.pick<T>(from: [T], count: Int, rng: inout G) -> [T]   // now generic
SentencePicker.pick(from: [SentenceEntry], level: Int, count: Int, rng: inout G) -> [SentenceEntry]  // in WordPicker.swift
```
- [ ] **Step 1: Write the failing tests:**
  - Saving with `.ordenarPalabras, level: 3, punctuation: true` stores those values.
  - The letters call stores `level == nil`.
  - `levelMarks`: sessions at levels [1, 1, 2, 2, 1] (dated in order) → marks at sessions 0, 2 and 4 with levels 1, 2, 1. Sessions with nil level are skipped. Other skills are ignored.
  - `SentencePicker`: only the requested level is returned. A count larger than available returns all of them. A level with none returns `[]`.
- [ ] **Step 2:** Run. Expected: compile failure.
- [ ] **Step 3:** Implement. Update the letters-game call site to pass `skill: .ordenaLetras`.
- [ ] **Step 4:** Run all unit tests. Expected: pass.
- [ ] **Step 5:** Commit `feat: record sessions with level and mark level changes`.

### Task 5: Backup format v2

**Files:** Modify `LectoBase/Logic/Backup.swift`; test `BackupTests.swift`.

**Interfaces:**
- `BackupFile.currentVersion = 2`.
- New optional fields, so v1 files decode:
  - `sentencesPerSession: Int?`
  - `sentences: [SentenceDTO]?`, where `SentenceDTO { id, text, emojis, level, createdAt }`
  - `PatientDTO.sentenceLevel: Int?`, `PatientDTO.sentencePunctuation: Bool?`
  - `SessionDTO.level: Int?`, `SessionDTO.punctuation: Bool?`
- Export always writes them.
- `decodeAndValidate` first decodes a small `struct Header: Decodable { app: String?; formatVersion: Int? }`. A wrong app or a missing version means `.invalidFile`; a version above `currentVersion` means `.unsupportedVersion`. Only then does it decode the full file.
- Validation adds: `sentencesPerSession` in 1–50 when present; sentence levels in 1–5 with non-empty text and emojis; patient levels in 1–5 when present.
- Import:
  - Deletes all sentences too.
  - Inserts the file's sentences, or `StarterSentences.all` when `sentences == nil`.
  - Patients default to level 1, punctuation off.
  - Sets `sentencesPerSession` (default 10) and `didSeedSentences = true`.

- [ ] **Step 1: Write the failing tests:**
  - `testRoundTripV2`: populate adds 2 sentences, Lucía at level 3 with punctuation on, `sentencesPerSession = 6`, and one `.ordenarPalabras` session at level 3. After the round trip, all of these are equal.
  - `testImportsV1File`: a hand-written v1 JSON string with formatVersion 1, one patient and one session. After import: `sentenceLevel == 1`, `sentencePunctuation == false`, sentence count `== StarterSentences.all.count`, `sentencesPerSession == 10`.
  - `testNewerVersionWithUnknownShape`: `{"app":"LectoBase","formatVersion":3,"patients":"x"}` throws `.unsupportedVersion`.
  - `testRejectsBadSentenceLevel`: an exported file with a sentence level edited to 9 throws `.invalidFile`.
- [ ] **Step 2:** Run `-only-testing:LectoBaseTests/BackupTests`. Expected: the new tests fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: all `BackupTests` pass.
- [ ] **Step 5:** Commit `feat: backup format v2 with sentences and levels`.

### Task 6: Patient level and punctuation in Admin

**Files:**
- Modify: `LectoBase/Logic/PatientRules.swift`, `LectoBase/Features/Patients/PatientFormView.swift`, `LectoBase/Features/Home/HomeView.swift`
- Test: `PatientRulesTests.swift`

**Interfaces:**
- `PatientDraft` gains `var sentenceLevel = 1` and `var sentencePunctuation = false`. `init(patient:)` copies them.
- `validate` returns them in its success tuple as `level: Int, punctuation: Bool`. The level is clamped to 1–5.

- [ ] **Step 1:** Write a failing test. `PatientDraft(patient:)` copies level 4 and punctuation on, and `validate` returns them.
- [ ] **Step 2:** Run it. Expected: fails.
- [ ] **Step 3:** Implement. In the form, add a section with `Stepper("Nivel de frases: \(n)", 1...5)` and `Toggle("Puntuación en las frases")`. Save writes both fields to the patient. Change the Admin row to `"\(age) años · nivel \(level) · se muestra como «\(displayName)»"`.
- [ ] **Step 4:** Run the unit tests. Expected: pass.
- [ ] **Step 5:** Commit `feat: set each patient's sentence level and punctuation`.

### Task 7: Sentence list and editor in Ajustes

**Files:**
- Create: `LectoBase/Features/Admin/SentenceListView.swift`, `LectoBase/Features/Admin/SentenceFormView.swift`
- Modify: `LectoBase/Features/Admin/SettingsView.swift`

**Behaviour:**
- Ajustes gains `Stepper "Frases por sesión: N"` (1–50, saved like words) and `NavigationLink "Lista de frases (N)"`.
- The list:
  - Has one section per level, "Nivel L (count)".
  - Shows each row as `emojis` (spaced) plus the text.
  - Tapping a row edits it. Swipe shows "Eliminar". The toolbar has "Añadir frase".
  - When empty, it shows "No hay frases. Añade alguna para poder jugar."
- The form:
  - Has a "Frase" field, an "Emojis" field (placeholder "Toca y elige de 1 a 4 emojis"), and a "Nivel" picker 1–5, segmented, defaulting to 1 for new sentences.
  - Shows a large preview of the emojis.
  - Validates with `SentenceRules.validate(existing:)`, passing all other sentences' texts, and shows errors inline. Guardar / Cancelar.
- Presentations go on the List/Form, not on a Section (see the v1 iPad note).

- [ ] **Step 1:** Write a failing UI test, `testSentenceEditor`:
  1. Enter Admin and go to Ajustes.
  2. "Lista de frases (1)" exists.
  3. Open it, Añadir frase, type `"El Gato Duerme."` with emojis `"🐱😴"`, level 2, Guardar.
  4. A row "el gato duerme." exists under "Nivel 2 (1)".
  5. Add the same text again: the error "Esa frase ya está en la lista." appears.
- [ ] **Step 2:** Run it. Expected: fails.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run it. Expected: passes. Also run `testSettings`. Expected: passes.
- [ ] **Step 5:** Commit `feat: sentence list and editor in Ajustes`.

### Task 8: The sentence game screen

**Files:**
- Rename: `LectoBase/Features/LetterGame/` → `LectoBase/Features/Game/`. In it:
  - `LetterGameView` → `OrderGameView`
  - `LetterGameSummaryView` → `GameSummaryView`
  - `LetterTileView` → `TileView`, taking `text: String`
- Create: `LectoBase/Features/Game/WrapLayout.swift`
- Modify: `LectoBase/Features/Skills/SkillCardsView.swift`, `LectoBase/Model/Skill.swift`

**Interfaces:**
```swift
enum GameKind { case letters, sentences
    var skill: Skill; var progressLabel: String /* "Palabra" / "Frase" */; var hintedTitle: String /* "Palabras con pista:" / "Frases con pista:" */ }
OrderGameView(patient: Patient, kind: GameKind, round: GameRound)
```
**Behaviour:**
- `.letters` looks and behaves exactly as today.
- `.sentences`:
  - The toolbar shows "Frase i de N".
  - Every slot has the same width: the widest piece's text width at the tile font, plus padding.
  - Pool tiles are sized to their own text.
  - Slots and the pool each use `WrapLayout`, a `Layout` that wraps onto new lines and centres each line.
  - Font: 44pt bold rounded, scaled down to a minimum of 28pt when the slots would need more than 2 lines.
  - The pool keeps each tile's original spot, as in letters.
- Hint sheet: shows `item.emoji` with spaces between the emojis, at 160pt for sentences.
- On finish: `SessionRecorder.save(round:skill:kind.skill, patient:, level:, punctuation:)`, with level and punctuation from the patient for sentences and nil for letters.
- Summary shows `kind.hintedTitle`. "No se usó ninguna pista." stays.
- `Skill.isAvailable` is true for `.ordenaLetras` and `.ordenarPalabras`.
- Skill cards:
  - Sentences pick `SentencePicker.pick(level: patient.sentenceLevel, count: settings.sentencesPerSession)`, mapped with `PuzzleItem.sentence(_:punctuation: patient.sentencePunctuation)`.
  - If the pick is empty, show the alert "No hay frases del nivel \(level). Añade frases en Admin.".
- Accessibility ids stay `slot-i`, `tile` and `hint-emoji`. The tile label is the piece text.

- [ ] **Step 1: Write the failing UI test** `testSentenceGame`:
  1. Create a patient.
  2. In Paciente mode, open `skill-ordenarPalabras`.
  3. "Frase 1 de 1" exists.
  4. Drag "el", "sol", "sale" into slots 0–2 using a `place(_ pieces: [String])` helper. It is `spell` generalised to labels; `spell` now calls it.
  5. There are no "." tiles, since punctuation is off by default.
  6. Pista shows `hint-emoji`. Close it, then Continuar.
  7. The summary shows "1 de 1 correctas", "0 de 1 correctas sin pista" and "Frases con pista:".
- [ ] **Step 2:** Run it. Expected: fails (the card is unavailable).
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the whole suite. Expected: all unit tests pass, plus 6 UI tests (5 old + `testSentenceEditor`) and `testSentenceGame`.
- [ ] **Step 5:** Take screenshots of the sentence game in portrait and landscape from the UI test (the existing `shot(_:)` helper) and check them: slots are equal width, the layout wraps, and nothing is clipped.
- [ ] **Step 6:** Commit `feat: playable Ordenar las palabras`.

### Task 9: Empty level, punctuation on, and progress marks

**Files:**
- Modify: `LectoBase/Features/Progress/PatientProgressView.swift`
- Test: `LectoBaseUITests/LectoBaseFlowUITests.swift`

**Behaviour:**
- In the *Ordenar las palabras* chart, add `RuleMark(x: mark.date)` for each `ProgressSeries.levelMarks`, annotated "Nivel N" at the top, in grey dashed style.
- Session rows for sentences append " · nivel N" and, when punctuation was on, " · con puntuación".

- [ ] **Step 1: Write the failing UI tests:**
  - `testEmptyLevelShowsMessage`: create a patient with "Nivel de frases" set to 5. Opening the sentence card shows "No hay frases del nivel 5. Añade frases en Admin."
  - `testPunctuationOnAndProgress`:
    1. Create a patient with punctuation on.
    2. Play, placing "el", "sol", "sale" and "." in slots 0–3, then Continuar.
    3. The summary shows "1 de 1 correctas".
    4. Back in Admin, open the patient's progress. A row containing "nivel 1 · con puntuación" exists, and the text "Nivel 1" exists in the chart section.
- [ ] **Step 2:** Run them. Expected: the progress assertions fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the whole suite. Expected: all pass.
- [ ] **Step 5:** Commit `feat: show sentence levels in progress`.
