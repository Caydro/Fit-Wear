# FitWear design language

Direction: **warm, considered wardrobe exchange** (Balanced variant). Serif display headings, clean sans body, cream surfaces, large rounded cards, soft warm shadows, pill chips, generous space. Source of truth in code: `lib/core/theme/`.

## Colour (measured from the logo)

| Token | Hex | Use |
|---|---|---|
| Crimson | `#C22A44` | Primary actions, active states (light theme) |
| Wine | `#8B1B31` | Secondary, emphasis, dark splash background |
| Rose | `#E96D7D` | Decoration only (fails text contrast on cream) |
| Ink | `#310D14` | Text on light surfaces |
| Cream | `#F8F7F3` | Light background |
| Night surface | `#1A1113` | Dark background |
| Night primary | `#FFB2BA` | Primary in dark theme |

Rules:
- Widgets never use hex values; they read `Theme.of(context).colorScheme` or `context.tokens`.
- Errors always show an icon and text, never colour alone: the error red is close to the brand crimson.
- `test/core/theme/contrast_test.dart` fails if any text/background pair drops below WCAG AA (4.5:1).

## Type

| Script | Headings (20 px and up) | Body |
|---|---|---|
| Latin | Fraunces (variable) | Manrope (variable) |
| Arabic | Amiri | IBM Plex Sans Arabic |

Fonts are bundled (OFL, licences shown in the app's licence page). The other script is the fallback, so mixed text renders well. Scale 1.2 on a 16 px base: 11, 12, 14, 16, 20, 23, 28, 33, 40, 48. Arabic gets taller line height and no negative tracking.

## Spacing, shape, size

- Spacing (`AppSpacing`): 4, 8, 12, 16, 24, 32, 48.
- Radius (`AppRadii`): input 14, button 16, card 20, sheet 28, chip pill.
- Tap targets at least 48x48 dp; buttons 52 dp tall.
- Shadows (`FitWearTokens`): soft and raised, wine-tinted in light mode.

## Motion

- 150 / 250 / 300 ms, standard easing; the exchange arrows turn once every 1.2 s.
- Intro: arrows turn, FW mark bounces in, wordmark slides up; 1.8 s total, skipped as soon as startup is done.
- "Reduce motion" on: the loader pulses instead of spinning, the intro fades, skeletons stop shimmering.

## States every screen handles

Loading (skeleton or `FwLoader`), empty (`EmptyView` with one action), error (`ErrorView` with retry), offline (banner in the shell), service unavailable (circuit open message).

## Review tool

Dev and staging builds: Profile tab, "Open design system" shows every token and shared widget, with language and theme switches.
