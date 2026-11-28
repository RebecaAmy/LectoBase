# LectoBase — iPad app, first version — Design

Date: 2026-11-28
Status: Draft, awaiting approval

## Intent

LectoBase is an iPad app for a speech therapist to use in sessions with patients
(mostly children). The patient plays short language games on the iPad; the
therapist registers patients and follows each patient's progress over time.

The therapist will run it on their own iPad during development (free Apple ID,
reinstalled from Xcode every 7 days) and may publish it to the App Store later.

The first version delivers the full app shell (patients, admin, progress) and
**one** game: *Ordena las letras*. The other three skills come later, one at a
time.

## Goals

- Register patients and keep their data on the iPad.
- Two modes on the home screen: **Paciente** (for the patient) and **Admin**
  (for the therapist, behind a 4-digit PIN).
- Four skill cards per patient, one of them playable: *Ordena las letras*.
- Every finished exercise is saved, and Admin shows each patient's accuracy
  over time as a line graph.
- The therapist can edit the word list (add, edit, delete) and the number of
  words per session.

## Non-goals (this version)

- The other three games (*Ordenar las palabras*, *Conciencia fonológica*,
  *Conciencia silábica*). Their cards exist but are not playable.
- Cloud sync, automatic backups, user accounts, several therapists, several devices.
- Android, iPhone layouts, Mac.
- Audio, voice recording, word levels/difficulty, per-patient word lists.
- App Store submission (but nothing should block it later).

## Anti-goals (would be a failure even if it works)

- **Any text in a language other than Spanish** visible to the user, including
  system-provided labels where we control them.
- **Any right/wrong feedback during the game** (colours, sounds, ticks, shakes,
  letters snapping back). The therapist was explicit about this.
- **Losing a patient's history.** Data must persist across app updates and the
  7-day free-account reinstalls from Xcode.
- A patient being able to reach Admin data (surnames, ages, scores) without the
  PIN.

## Constraints

- Hardware: iPad 11-inch (A16). Development Mac: macOS 26.6, Xcode 27.2.
- Language: Spanish (Spain) only. Development region `es`; no English
  localization in the project.
- Patient data is health-related: stored only on the device, nothing sent over
  the network. No analytics or third-party SDKs.
- Users are young children: large touch targets, big letters, minimal text on
  patient-facing screens.

## Approaches considered

1. **Native SwiftUI app (chosen).** SwiftUI + SwiftData for storage + Swift
   Charts for the graphs, no third-party dependencies. Best drag-and-drop feel,
   data stays on the device, and the same project goes to TestFlight and the
   App Store. Downside: Apple devices only.
2. **Cross-platform (Flutter / React Native).** Would allow Android later, but
   still needs Xcode for iPad builds and adds a layer and more setup. Not worth
   it with no Android plan.
3. **Web app on the home screen (PWA).** No Xcode needed, but Safari can delete
   local data under storage pressure. Unacceptable for patient history.

The therapist picked **1**.

## Decisions made with the therapist

### Home screen
- A toggle at the top: **Paciente | Admin**. The app opens in Paciente mode.
- **Paciente mode:** list of patients showing only their **Nombre visible**
  (the first name unless the therapist changed it, see Patients). Tapping one
  opens the patient's skill cards.
- **Admin mode:** list of patients showing **name, surname and age**. Tapping
  one opens that patient's **progress** (not the games). A **Nuevo paciente**
  button is shown only in Admin.

### PIN
- 4 digits. Created on first launch before anything else.
- Required every time the toggle switches to Admin. Switching back to Paciente
  needs no PIN.
- Can be changed from Admin.
- No recovery: a forgotten PIN means reinstalling, which wipes the data. (I
  offered a written recovery code; the therapist did not ask for it.)

### Patients
- Fields: **Nombre**, **Apellido**, **Edad** (whole years, as typed by the
  therapist), and **Nombre visible**.
- **Nombre visible** is what Paciente mode shows. It defaults to the first
  name; the therapist changes it only when names clash (e.g. "Lucía P.",
  "Lucía 🦊").
- When creating or editing a patient, if the Nombre visible is already used by
  another patient, the app warns and asks the therapist to change it
  (comparison ignores case and accents).

### Backup (Exportar / Importar copia)
- In Admin, **Exportar copia** writes all data (patients, sessions, words,
  words-per-session setting) to one file and opens the share sheet, so it can
  be saved to Files or AirDropped to the Mac.
- **Importar copia** reads such a file and **replaces** all current data, after
  a confirmation that says so. The PIN is not part of the backup.
- Why: moving from the free Apple ID to a paid developer account makes the
  App Store build a different app with empty storage. Export/import carries
  the history across, and also protects against a lost or broken iPad.
- The file format is versioned so future app versions can still read old
  backups.

### Skill cards (patient screen)
Four large card buttons, in this order:
1. Ordena las letras — playable
2. Ordenar las palabras — not yet
3. Conciencia fonológica — not yet
4. Conciencia silábica — not yet

More cards will be added later, so the list of skills must be easy to extend.

### Game: Ordena las letras
- One word at a time. Empty slots (one per letter) on top; the word's letters,
  scrambled, below.
- The patient **drags** letters into slots. Letters can go into any slot, in
  any order, and can be dragged out again or moved to another slot.
- **No feedback** on whether a letter or word is right.
- **Pista** button: shows the word's picture (emoji) large. Using it marks the
  word as "con pista" for this session.
- **Continuar** button: always enabled, whether the word is complete or not,
  right or wrong. Moves to the next word.
- A progress label like "Palabra 3 de 10".
- After the last word: a **summary** with
  - "X de N correctas"
  - "Y de N correctas sin pista"
  - the words where the hint was used.
- **A word is correct** only if every slot holds the right letter. An
  unfinished word is incorrect. Identical letters (the two A's in CASA) are
  interchangeable.
- Letters are shown in **uppercase**, keeping accents and Ñ (CAMIÓN, NIÑO).

### Words
- The app ships with a starter list of about 40 simple Spanish (Spain) words,
  3–7 letters, each with an emoji, for example casa 🏠, sol ☀️, gato 🐱.
- The therapist can **add, edit and delete** words in Admin. Each word has its
  text and one emoji.
- **Words per session:** one global number, set in Admin, default **10**. Each
  session picks that many words at random from the list (no repeats within a
  session).

### Progress (Admin → patient)
- One section per skill. For each: a **line graph**, X = session date,
  Y = % correct, with **two lines**: *Correctas* and *Correctas sin pista*.
- Below the graph, the list of past sessions with date and both scores.
- Skills without a game yet show "Sin datos todavía".

### What each finished session stores
- Patient, skill, date and time, number of words, number correct, number
  correct without hint.
- For each word: the word (text and emoji, copied at the time of the session),
  whether it was correct, whether the hint was used, and what the patient
  placed.

The per-word detail is not shown in v1 beyond the summary screen, but it is
stored so per-word views can be added later without losing history.

## Builder's calls (made by Claude, not discussed — open to correction)

- **Platform target:** iPadOS 18 minimum, iPad only. Portrait and landscape
  both supported.
- **Storage:** SwiftData for patients, words and sessions. The PIN is stored in
  the Keychain as a hash, not in plain text. Settings (words per session) in
  SwiftData or `UserDefaults`.
- **Sessions are saved only when finished** (the summary appears). Leaving a
  game early asks for confirmation and saves nothing.
- **Admin mode ends** when the app goes to the background, so the iPad returns
  to Paciente mode if it's handed back to a child after a pause.
- **Edit and delete patients** in Admin. Deleting asks for confirmation and
  also deletes that patient's history.
- **Word editing rules:** a word must be 2–10 letters, letters only (Spanish
  alphabet including Ñ and accented vowels), and must have exactly one emoji.
  Words are stored and compared in uppercase.
- **Fewer words than the session size:** the session uses all words. With an
  empty word list, the game card shows a message to add words in Admin.
- **Scrambling** never shows the word already in the right order (when the
  word has at least two different letters).
- **Deleting or editing a word** doesn't change past sessions, which keep their
  own copy of the word.
- **Not-yet-available skill cards** are visible but dimmed, labelled
  "Próximamente", and do nothing when tapped.

## Left to the builder

- Visual style (colours, fonts, card look), as long as it's child-friendly,
  high-contrast, and gives no right/wrong signals in the game.
- How the emoji is chosen when adding a word (emoji keyboard in a text field,
  a curated grid, or both).
- The exact starter word list, within the rules above.
- Code structure, naming, and test approach. The scoring, scrambling and
  word-selection logic should have unit tests.
- Bundle identifier and signing setup (the therapist's free Apple ID for now).
