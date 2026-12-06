# Design system

LectoBase's look comes from the Stitch project **"Fonoclic: Conciencia Fonológica"**
and its design system **"LectoJuego — Sistema de Diseño Neutral"**. The Swift
implementation is in `LectoBase/Theme/`. The rules for using it are in
[CLAUDE.md](../CLAUDE.md#theme-mandatory-for-all-ui-code).

## Where things are

| File | Contents |
|---|---|
| `Theme/Theme.swift` | `Theme.Colors`, `Spacing`, `Radius`, `Border`, `Size`, `Motion`; `Color(hex:)`, `Color(light:dark:)` |
| `Theme/Typography.swift` | `ThemeTextStyle` (12 styles), `FontName`, `.themeFont(_:)`, `Font.theme(_:)` |
| `Theme/Components/ThemeButtons.swift` | Primary, secondary, icon button styles; `PressableSurface` |
| `Theme/Components/ThemeCards.swift` | `.themeCard()` and the tappable `.themeCard` button style |
| `Theme/Components/ThemeBadges.swift` | `ThemeBadge`, `NumericBadge`, `DotBadge` |
| `Theme/Components/ThemeTable.swift` | `ThemeTable`, `.themeTableRow(isSelected:)` |
| `Theme/ThemeGallery.swift` | Every token and component on one screen (Xcode preview, light and dark) |
| `Resources/Fonts/` | Red Hat Display, Commissioner, Source Code Pro (OFL licensed) |
| `LectoBaseTests/ThemeTests.swift` | Fonts load and cover Spanish characters; colours resolve per mode |

## Token names: design → Swift

The design uses kebab-case Tailwind names; Swift uses camelCase. Tailwind classes in
the Stitch HTML are prefixed with the mode (`bg-light-surface-container-low`); in
Swift the colour switches mode by itself, so drop the prefix.

| Design (Stitch / Tailwind) | Swift |
|---|---|
| `light-primary`, `dark-primary` | `Theme.Colors.primary` |
| `light-on-surface-variant` | `Theme.Colors.onSurfaceVariant` |
| `success-container` (same in both modes) | `Theme.Colors.successContainer` |
| `gutter-xs / sm / md / lg / xl` (4/8/16/24/32) | `Theme.Spacing.xs / sm / md / lg / xl` |
| `section` (48), `page-margin` (24) | `Theme.Spacing.section`, `Theme.Spacing.pageMargin` |
| `rounded-sm / DEFAULT / md / lg / xl / full` | `Theme.Radius.sm / base / md / lg / xl / full` |
| `border` / `border-2` / `border-b-4` / `border-b-8` | `Theme.Border.thin / thick / pressEdge / tileEdge` |
| `min-h-[56px]`, `w-14 h-14` | `Theme.Size.buttonPrimary`, `Theme.Size.iconButton` |
| `display-lg`, `headline-md`, `label-sm`, … | `.themeFont(.displayLg)`, `.headlineMd`, `.labelSm`, … |
| `duration-state-change` / `surface-enter` / `tile-bounce` | `Theme.Motion.stateChange / surfaceEnter / tileBounce` |
| Tailwind spacing scale (`p-3` = 12, `p-5` = 20, `gap-6` = 24) | multiply the number by 4 and use the matching token, or the literal when no token fits (e.g. 12, 20) |

Usage notes from the design:

- **Surfaces:** page background `background`/`surface` (cream); cards and tiles
  `surfaceContainerLowest` (white); panels and headers `surfaceContainerLow`; empty
  slots `surfaceContainer`. Borders are `outlineVariant`.
- **Pressable look:** buttons, interactive cards and tiles have a thicker bottom
  edge instead of shadows (`PressableSurface`).
- **Colour roles:** teal `primary` for actions, slate `secondary` for badges, gold
  `tertiary` for highlights/rewards, `success`/`warning` only for feedback,
  `error` only in Admin.
- **Child area:** big touch targets (56–72pt), one task per screen, minimal text.
  **Admin area:** denser, tighter radii (`base`, `md`), tables.

## Reading the Stitch project

- Project: <https://stitch.google.com/projects/1994744029048836901> (we have
  *commenter* access: read only, the MCP can't edit it).
- With the Stitch MCP: `list_screens` with project id `1994744029048836901`, then
  `download_file` with a screen's `htmlCode.name` to get its HTML (Tailwind). The
  API returns no screenshots, only HTML. `list_design_systems` returns the tokens and
  component HTML.
- The HTML is a mock-up: translate its layout into SwiftUI with theme tokens; don't
  copy its text where the specs decide otherwise (see "When the Stitch design and the
  specs disagree" in CLAUDE.md).

### Screens

| Stitch screen | Screen id | Closest existing view |
|---|---|---|
| Mapa del sitio | `node_10054247916724577698` | (navigation overview) |
| 01 · Inicio (Homepage) | `node_8027418342058558672` | `Home/HomeView` |
| 02 · Acceso Administración (PIN y error) | `node_6774123466245486598` | `Home/PINEntryView`, `Common/PINPad` |
| 03 · ¿Quién eres? (Selector de alumno) | `node_13852010501353051604` | `Home/HomeView` (Paciente list) |
| 04 · Inicio del alumno | `node_5210155984498503037` | `Skills/SkillCardsView` |
| 04b · Inicio del alumno (Sin actividad) | `node_10607773354980363835` | `Skills/SkillCardsView` |
| 05 · Selector de nivel | `node_13144680398780280561` | — |
| 06 · Lista de ejercicios del nivel | `node_17366489985707291545` | — |
| 07 · Resultado del ejercicio | `node_465367620705974053` | `Game/GameSummaryView` |
| 08 · Mis logros | `node_4820668848484575207` | — |
| Ej 01 · Sílabas desordenadas | `node_15057018269197139701` | `Game/OrderGameView` (closest pattern) |
| Ej 02 · Letras desordenadas | `node_12095649008529082308` | `Game/OrderGameView` (letters) |
| Ej 03 · Cuenta y separa las sílabas | `node_3655583157603708248` | — |
| Ej 04 · Palabra secreta / Código secreto | `node_12658963218745632387` | — |
| Ej 05 · La misma sílaba / el mismo sonido | `node_66116174738704520` | — |
| Ej 06 · Palabras que riman | `node_6957573834028835905` | — |
| Ej 07 · El intruso | `node_17200147010083793097` | — |
| Ej 08 · Quita una sílaba | `node_9843062065300274491` | — |
| Ej 09 · Añade una sílaba | `node_15587155246930745675` | — |
| Ej 10 · Cambia sílabas | `node_16588021583493038689` | — |
| Ej 11 · Cambia sonidos | `node_7671757492991831032` | — |
| Ej 12 · Dale la vuelta a las sílabas | `node_244520033209337045` | — |
| Ej 13 · El tren de las sílabas | `node_11648972451167029645` | — |
| Ej 14 · Letras y sonidos | `node_2959325696696782400` | — |
| Admin 01 · Panel principal | `node_1153850196230937201` | `Home/HomeView` (Admin list) |
| Admin 02 · Alumnos | `node_4783382384019900866` | `Home/HomeView` (Admin list) |
| Admin 03 · Ficha del alumno | `node_3738664594479827344` | `Patients/PatientFormView`, `Progress/PatientProgressView` |
| Admin 04 · Asignar ejercicios | `node_6014347440813729037` | — |
| Admin 05 · Progreso e informes | `node_5173812210609068230` | `Progress/PatientProgressView` |
| Admin 06 · Biblioteca de contenidos | `node_9347635862806714016` | `Admin/WordListView`, `Admin/SentenceListView` |
| Admin 07 · Editor de ejercicio | `node_4703383860792844417` | `Admin/WordFormView`, `Admin/SentenceFormView` |
| Admin 08 · Ajustes | `node_6198864598645789375` | `Admin/SettingsView` |

A dash means the app has no such screen yet; building one is a new feature that
needs the therapist's agreement first.

## Known design quirks

- The primary button's bottom edge is `on-primary-container` (#E4FDFF), almost
  invisible on cream in light mode. Implemented as designed.
- `success`/`warning` colours are the same in light and dark mode, as in the design.
- The Stitch screens are light mode only; the theme supports dark mode because the
  design system defines it. The app follows the system appearance.
