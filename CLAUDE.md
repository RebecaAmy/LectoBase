# LectoBase

iPad app (SwiftUI + SwiftData, iOS 18, Swift 6) that a speech therapist uses in
sessions with children. The child plays short Spanish reading/phonological games;
the therapist manages patients and follows their progress behind a 4-digit PIN.
No third-party dependencies, no network, all data stays on the iPad.

The therapist is the product owner. Decisions they made are recorded in the specs
(see [Documentation](#documentation)): read the relevant spec before changing
behaviour.

## Commands

```bash
# Regenerate the Xcode project. Run after adding/removing files or editing project.yml.
xcodegen generate

# Unit tests
xcodebuild test -project LectoBase.xcodeproj -scheme LectoBase \
  -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M5)' \
  -only-testing:LectoBaseTests

# UI tests (full flow on a throwaway in-memory database, launched with -uitest)
xcodebuild test -project LectoBase.xcodeproj -scheme LectoBase \
  -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M5)' \
  -only-testing:LectoBaseUITests
```

`project.yml` is the source of truth for the Xcode project (XcodeGen). Never edit
`LectoBase.xcodeproj` or `LectoBase/Info.plist` by hand: change `project.yml` and
regenerate.

## Project map

```
LectoBase/
  App/          Entry point (LectoBaseApp), RootView and navigation `Route`s
  Model/        SwiftData models (Patient, Word, Sentence, ExerciseSession, AppSettings)
  Logic/        Pure, testable logic: game rules, puzzles, PIN store, backup, progress
  Data/         Seeder and starter words/sentences
  Features/     SwiftUI screens, one folder per area
    Home/         Home (Paciente | Admin toggle), PIN entry
    Onboarding/   First-launch PIN creation
    Patients/     Patient form
    Skills/       Skill cards for a patient
    Game/         Ordering games (letters, sentences), tiles, summary
    Progress/     Patient progress charts (Admin)
    Admin/        Ajustes: words, sentences, PIN, backup
    Common/       Shared views (PIN pad)
  Theme/        Design system: tokens, typography, components  ← see below
  Resources/    Assets and bundled fonts
LectoBaseTests/   Unit tests (logic, models, theme)
LectoBaseUITests/ End-to-end flow tests
docs/             Specs, plans and design-system reference
```

Put logic in `Logic/` (plain Swift, unit-tested) and keep views thin.

## Theme: mandatory for all UI code

The app is being aligned with the Stitch design **"Fonoclic: Conciencia
Fonológica"**. Its design system ("LectoJuego — Sistema de Diseño Neutral") is
implemented in `LectoBase/Theme/`. **Every view you create or modify must use it.**

Rules:

1. **Colours:** only `Theme.Colors.*`. No `Color.red`, `.orange`, `Color(.systemBackground)`,
   `.secondary`, `.primary`, hex literals or `Color(red:…)` in views. Text/icons on a
   coloured background use the matching `on…` colour (`onPrimary` on `primary`).
2. **Text:** only `.themeFont(.style)` (or `Font.theme(.style)` where only a `Font`
   fits). No `.font(.title)`, `.font(.system(size:))` or `Font.custom` in views.
3. **Spacing, radii, borders, sizes:** use `Theme.Spacing`, `Theme.Radius`,
   `Theme.Border`, `Theme.Size`. No magic numbers for these. Child-facing touch
   targets are at least `Theme.Size.childTouchTarget` (56pt).
4. **Animation:** `Theme.Motion.*`, and respect Reduce Motion
   (`Theme.Motion.animation(_:reduceMotion:)`).
5. **Components first:** use the existing components before building new ones:
   `.buttonStyle(.themePrimary / .themeSecondary / .themeSecondaryCompact /
   .themeIcon / .themeIconFilled / .themeCard)`, `.themeCard()`, `ThemeBadge`,
   `NumericBadge`, `DotBadge`, `ThemeTable`, `PressableSurface`.
6. **New reusable component?** Add it to `LectoBase/Theme/Components/`, built only
   from tokens, and add it to `ThemeGallery.swift`.
7. **Missing token?** Don't hard-code a value. Add it to `Theme.swift` (with a
   comment saying where it comes from in the design) and say so in your summary.
8. **Touching an old view?** Migrate the parts you touch to the theme. Code written
   before the theme still uses system styles; don't copy those patterns.
9. **Icons:** the design uses Material Symbols; use the closest SF Symbol.
10. **Fonts:** bundled in `Resources/Fonts` and registered under `UIAppFonts` in
    `project.yml`. A new font file needs both, plus `FontName` and `ThemeTests`.

Quick reference:

```swift
Text("Ordena las sílabas")
    .themeFont(.headlineMd)
    .foregroundStyle(Theme.Colors.onSurface)

Button("Comprobar", systemImage: "checkmark") { … }.buttonStyle(.themePrimary)

VStack(alignment: .leading, spacing: Theme.Spacing.sm) { … }
    .themeCard()

ThemeBadge("Nivel 1")                       // .secondary, .primary, .neutral, .success, .warning
```

Token names, the full screen list and how to read the Stitch screens are in
[docs/design-system.md](docs/design-system.md).

### When the Stitch design and the specs disagree

The specs hold the therapist's decisions and **win** over the Stitch mock-ups.
Known conflicts:

- **No right/wrong feedback during games.** The Stitch exercise screens show
  success ("¡Muy bien!") and "¡Inténtalo otra vez!" states. The therapist was
  explicit that games give no right/wrong signal, so don't add them unless the
  therapist changes that decision.
- **Naming:** Stitch says "alumno"; the app says **"paciente"**. Keep "paciente".
- **Navigation/flows:** Stitch's sitemap (student homepage, levels, achievements,
  admin dashboard) is broader than what exists. Build the existing flows with the
  new look; new screens need the therapist's go-ahead.

Ask the user when a design change might contradict a spec.

## Product rules (from the specs)

- **Spanish only** (Spain). All visible text is Spanish, sentence case. Child-facing
  copy is short, warm and never says "Error", "Mal" or "Incorrecto".
- **Paciente / Admin modes.** Admin needs the PIN every time. A child must never
  reach Admin data (surnames, ages, scores) without it. Leaving the app or switching
  to Paciente closes every Admin screen, sheet and alert.
- **Never lose patient history.** SwiftData model changes need a migration (see
  `MigrationTests`), and the backup format is versioned (`Logic/Backup.swift`).
- **Privacy:** health-related data. Nothing goes over the network, no analytics, no
  third-party SDKs.

## Workflow

- Work on a feature branch; open a PR into `main`.
- Write or update tests for logic changes; run the unit tests before committing.
- Specs live in `docs/superpowers/specs/`, implementation plans in
  `docs/superpowers/plans/`. New features get a spec agreed with the user first.

## Documentation

- [docs/design-system.md](docs/design-system.md): theme tokens, Stitch project,
  screen list and how to read the designs.
- [docs/superpowers/specs/2026-11-28-lectobase-ipad-app-design.md](docs/superpowers/specs/2026-11-28-lectobase-ipad-app-design.md):
  v1 product decisions (modes, PIN, patients, backup, *Ordena las letras*, progress).
- [docs/superpowers/specs/2026-12-02-ordenar-palabras-design.md](docs/superpowers/specs/2026-12-02-ordenar-palabras-design.md):
  *Ordenar las palabras* (sentences, levels, punctuation).
- `docs/superpowers/plans/`: implementation plans for the above.
