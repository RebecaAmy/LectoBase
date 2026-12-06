# LectoBase: *Ordenar las palabras*, design

Date: 2026-12-02
Status: Draft, awaiting approval
Builds on: `2026-11-28-lectobase-ipad-app-design.md` (v1). Everything there
still applies unless this document says otherwise.

## Intent

The second playable skill. The patient gets the words of a sentence, shuffled,
and drags them into order: "bocadillo / come / niño / el" → "el niño come
bocadillo".

The therapist's goals for this skill are syntactic structuring, sentence
comprehension, grammatical order and verbal working memory. Sentences get
harder as the patient progresses, so the therapist needs to choose each
patient's level and see in the progress graph when the level changed.

## Goals

- *Ordenar las palabras* card becomes playable.
- Sentences have a **level 1–5**. Each patient has a sentence level, set by
  the therapist in Admin; a session uses only sentences of that level.
- **Punctuation as tiles** (¿ ? ¡ ! . ,), switchable **per patient** in Admin.
- The therapist can add, edit and delete sentences in Admin. The app ships with
  a starter list covering all five levels.
- Sessions are saved and graphed like *Ordena las letras*; the graph shows where
  the patient's level changed.
- Backups include the new data, and old backups still import.

## Non-goals (this version)

- Real pictures for the hint (emojis only; pictures may come later).
- Automatic level changes based on results. The therapist decides.
- Audio, reading the sentence aloud.
- Per-patient sentence lists.
- *Conciencia fonológica* and *Conciencia silábica*.

## Anti-goals

All v1 anti-goals still hold, in particular:

- **No right/wrong feedback during the game.** No "Comprobar" that reveals
  anything; the patient just presses Continuar.
- **Nothing in a language other than Spanish.**
- **Losing history.** Updating an iPad that already has v1 data must keep every
  patient, session and word.
- The letters game must keep working exactly as now.

## Constraints

Same as v1: iPad 11-inch (A16), iPadOS 18+, SwiftUI + SwiftData + Swift Charts,
no third-party code, all data on the device.

## Approaches

1. **One shared "put pieces in order" core (chosen).** The letters game's tested
   slot logic (place, move, swap, take out, scoring with interchangeable
   identical pieces, drop targeting) is generalised to work on any piece
   (a letter, a word, a punctuation mark). Both games use it. Costs a refactor
   of tested letters-game code, protected by its existing tests. Pays off again
   for the next two skills, which are likely also ordering games.
2. **A separate copy for sentences.** Faster start, letters game untouched, but
   every later fix or change to dragging and scoring has to be done twice and
   the copies drift.

The therapist picked **1**.

## Decisions made with the therapist

### Game
- One sentence at a time. Empty slots on top, one per piece; the shuffled
  pieces below. Dragging works exactly like *Ordena las letras* (any slot, any
  order, drag out again, move between slots).
- **No feedback.** **Continuar** is always enabled and moves on, finished or not.
- **Pista**: shows the sentence's **combination of emojis** (e.g. 👦 🍽️ 🥪) large.
  Using it marks the sentence as "con pista".
- Progress label: "Frase 3 de 10".
- **Everything is lowercase**, the first word included ("el niño come
  bocadillo"). Accents and ñ kept.
- Summary after the last sentence, like the letters game:
  "X de N correctas", "Y de N correctas sin pista", and the sentences where
  the hint was used.

### Scoring
- A sentence is **correct only if every slot holds the right piece**. An
  unfinished sentence is incorrect.
- Identical pieces are interchangeable (two "el" in one sentence).
- When the patient's punctuation is on, punctuation pieces are part of the
  answer and must be placed too.

### Punctuation
- Punctuation marks are separate tiles, the same size and look as word tiles.
- **Per patient switch** in Admin: "Puntuación en las frases". When off, the
  sentence is played without its punctuation marks (no tiles, no slots for
  them). When on, they are pieces like any other.

### Levels
- Each sentence has a level 1–5. Each patient has a sentence level 1–5, set in
  Admin when creating or editing the patient.
- The levels follow the therapist's progression:
  1. 3 words
  2. 4 words
  3. 5–6 words
  4. with complements and adjectives
  5. complex: connectors, pronouns, subordinates
- Structures to cover across the starter list: subject + verb + complement,
  subject + verb + place, subject + verb + object + complement, negatives,
  questions, two actions.
- The progress graph marks where the patient's level changed.

### Sentences in Admin
- A sentence list in Ajustes, with add, edit, delete. Each sentence has its
  text, its emojis and its level.
- A separate setting **"Frases por sesión"**, apart from "Palabras por sesión".

## Builder's calls (made by Claude, not discussed — open to correction)

### Data
- **Sentence** (new, stored): text, emojis, level, created date. The text is
  stored lowercased (Spanish rules) with single spaces, punctuation written as
  typed ("¿el perro duerme?"). Pieces are worked out from the text when the
  game starts: words split on spaces, and each of ¿ ? ¡ ! . , becomes its own
  piece ("¿el perro duerme?" → ¿ · el · perro · duerme · ?).
- **Patient** gets `sentenceLevel` (default 1) and `sentencePunctuation`
  (default **off**: punctuation is the harder variant, the therapist turns it
  on).
- **Each saved session stores the level and the punctuation setting it was
  played with** (empty for letters sessions). The graph's level marks come from
  comparing consecutive sentence sessions, so changing a patient's level never
  rewrites history and no separate change log is needed.
- Session per-item results reuse the v1 result record: the sentence text as
  played (pieces joined with spaces), its emojis, what was placed (pieces joined
  with spaces, "_" for an empty slot), correct, hint used.
- **Settings** gets `sentencesPerSession` (default 10, range 1–50) and a
  `didSeedSentences` flag, separate from the words one, so an iPad that already
  has v1 gets the starter sentences on update without touching its words.

### Updating from v1
- The new fields all have defaults, so SwiftData's automatic (lightweight)
  migration applies. The builder must add a test that opens a store written
  with the v1 schema using the new schema and finds all v1 data intact. If
  automatic migration isn't enough, introduce a versioned schema with a
  migration plan.

### Rules for sentences (Admin editor)
- 2–12 words. Words use Spanish letters only (a–z, ñ, á é í ó ú ü); the only
  other characters allowed are the punctuation marks above and spaces.
- Emojis: 1–4 emojis, nothing else.
- Level: 1–5, chosen with a picker. The editor doesn't check that a sentence
  fits its level (word counts overlap between levels 3–5); the therapist
  decides.
- No two sentences with the same text (compared ignoring case and repeated
  spaces). Spanish error messages, inline, like the word editor.
- The list is grouped by level ("Nivel 1 (8)", …). Deleting or editing a
  sentence doesn't change past sessions.

### Picking sentences
- A session picks "Frases por sesión" sentences at random from the patient's
  level, no repeats. If there are fewer, it uses all of them.
- If the patient's level has no sentences, the card shows: "No hay frases del
  nivel N. Añade frases en Admin." (same pattern as the empty word list).
- Shuffling never shows the sentence already in order (when it has at least two
  different pieces).

### Starter list
- About 8 sentences per level (≈40), simple Spain Spanish, each with 1–4 emojis,
  covering the structures above. Questions and negatives appear from level 2,
  two actions and complements from level 4, connectors and subordinates in
  level 5. Each starter sentence has its punctuation written in (final "." or
  "¿…?"), so it is ready for patients with punctuation on.

### Screen
- Slots all have the same width (the widest piece in the sentence), so slot
  sizes give no hint about which word goes where. Pieces are sized to their
  text. Rows wrap onto a second line when the sentence doesn't fit, in both
  orientations.
- Tile and slot look match the letters game (neutral colours, no right/wrong
  signals). Text size large enough for a child; long sentences scale the text
  down to a readable minimum rather than scroll.

### Admin
- Patient form: "Nivel de frases" (stepper 1–5) and "Puntuación en las frases"
  (switch).
- Ajustes: "Frases por sesión: N" stepper and "Lista de frases (N)".
- Admin patient row adds the level, e.g. "7 años · nivel 2 · se muestra como «…»".

### Progress
- The *Ordenar las palabras* section uses the same chart (Correctas / Correctas
  sin pista). A vertical line with "Nivel N" marks each session whose level
  differs from the previous sentence session (and the first session).
- Each session row adds the level and, when on, "con puntuación".

### Backup
- Format version **2**: adds sentences, `sentencesPerSession`, each patient's
  level and punctuation switch, and each session's level and punctuation.
- Version 1 files still import: patients get level 1 and punctuation off, and
  since a v1 file has no sentences, the starter sentences are put in place.
- A file with a version newer than 2 shows "Esta copia se hizo con una versión
  más nueva de LectoBase. Actualiza la app." even when the rest of the file
  doesn't decode: the version is read before decoding the whole file (in v1 a
  newer file whose structure didn't decode showed "no es una copia válida").
- The migration test treats the schema at commit 59d1224 (the end of v1) as
  the frozen v1 baseline.

## Left to the builder

- Code structure and names, including how the letters-game core is generalised
  and how the game screens share code. The letters game's existing unit and UI
  tests must keep passing.
- The exact starter sentences and emojis, within the rules above.
- Tests: unit tests for piece splitting, shuffling, scoring with punctuation on
  and off, sentence rules, picking by level, level-change marks, backup v1 and
  v2 import and migration from v1; a UI test playing a short sentence session.
