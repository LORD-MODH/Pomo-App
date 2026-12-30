# POMO — Design Specification

Source of truth: the Stitch project **"Pomo — Native Pomodoro Timer"** (`projects/17336759627451373167`), design system asset **POMO** (`assets/84a9bef7b46a471fb154d94d9fa15163`).

The design system was used to generate the original 960×640 desktop screens — **Focus**, **Short Break**, and **Long Break** — and has been extended for v0.2.0 with the three-tab `TIMER | STATS | SETTINGS` switcher, the full-width in-app completion alert banner directly below the header, and the new **Settings** screen (theme picker, notification ringtone picker with `PREVIEW`, and auto-start toggle). Earlier iterations added updated timer screens (inline duration steppers on the phase cards plus a `RESET DEFAULTS (25/5/15)` ghost action) and the **Stats** screen (three summary cards and a recent-session log with a two-click `CLEAR LOG`). The native Blood app reproduces the canonical layout at 960×640, applies the selected theme and phase accent swap, and implements the timer, Stats, Settings, and completion alert described below.

Stitch screen/file references for the v0.2.0 design:

- Timer screen with completion banner + three-tab switcher: `f49b2353d3ba415d8727e2ba4448d0b3` (HTML `files/6c76b586be254d10a474bc67b339e6dd`).
- Settings screen (Theme Picker, Notification Ringtone, Auto-Start): `53de5c678b22462993e4e582d0e0dacb` (HTML `files/52ca02cbd3514a82bc39c26d92d8da6b`).
- Earlier timer screens (steppers + reset link): Focus screen `c1b61301839d4aab80e7f5ea55c66ef2` (HTML `files/7070137b80414d68998517908c53d193`), Short Break `1f2e7d8dfd384bea8298cfee31980bf3` (HTML `files/af8edeffe4134dd5b356e989702d764e`), Long Break `98b094ab2bcb46afa46d95f2f8e168b6` (HTML `files/c9565c125b69414c9fcf039b394392b8`).
- Stats screen: `3a38e5c023f646138bf635c4ac8e6df5` (HTML `files/d4cbde71a13e4079a29d0d14d149182b`).

## 1. Design principles

1. **Strictly square geometry.** Every window, panel, card, button, input, tab, pip, indicator, and progress bar has **0px corner radius**. There are no circles, pills, capsules, or squircles anywhere. The app enforces this with a shared base style (`square_base()` = `radius 0.0`, `CornerShape.Sharp`) spread into every style, and a unit test pins it.
2. **Themeable surface ramp and explicit button tokens.** `Brutalist Dark` (default) is a near-black neutral canvas (`#121316`) holding one raised timer panel and one status strip. Three additional palettes — `Tokyo Night`, `Monochrome`, and `Light Paper` — preserve the same token roles, contrast discipline, hairlines, and 0px geometry. Every interactive control uses explicit semantic tokens (`btn_secondary_*`, `btn_primary_*`, `stepper_*`, `tab_inactive_*`, `tab_active_*`) rather than relying on the native window theme, so light and dark palettes always paint their own fill/ink pair with WCAG AA text contrast (≥4.5:1). Light Paper keeps paper fills with dark ink and crisp dark borders on inactive tabs, `RESET`, `SKIP PHASE`, and the `-`/`+` steppers, reserving accent fills with light ink for active and primary buttons. A single phase accent at a time carries hierarchy.
3. **One accent per phase, per theme.** Focus is warm red/coral in the dark/color themes (white in Monochrome, brick in Light Paper), Short Break is teal, Long Break is periwinkle/blue. The accent drives the active phase tab, eyebrow dot, timer progress fill, primary button, active status-card border, filled round pips, and the completion banner fill.
4. **Mono time, tracked labels.** Time is set in a monospace display face with tabular digits; all labels and buttons are uppercase, semibold, and letter-spaced.
5. **Flat, bordered depth.** No drop shadows or gradients. Elevation is expressed only by surface tone and a 1px `outline-variant` border.
6. **Quiet completion feedback.** When a phase reaches `00:00`, a sharp **full-width completion alert banner** appears directly below the header in the **next phase's** accent with an uppercase message (`FOCUS COMPLETE — SHORT BREAK READY`, `FOCUS COMPLETE — LONG BREAK READY`, or `BREAK OVER — FOCUS READY`) and a right-aligned `CLICK TO DISMISS` hint. The timer panel also briefly tints and outlines itself in that next accent, then returns to rest. The banner stays until clicked or the next user action. No motion, bounce, or shadow is used; ringtone preview/playback and the macOS Notification Center banner are separate, graceful-failure effects.
7. **One top-level switch.** `TIMER`, `STATS`, and `SETTINGS` are a single square segmented control in its own full-width band under the header. Phase tabs remain inside the Timer view; Stats and Settings replace the Timer main area while keeping the brand, optional `AUTO` indicator, and round tracker in the header.

## 2. Color tokens

All values below are the Stitch "POMO" design-system tokens. They are implemented verbatim in `view.blood`.

### Neutral surfaces and ink

| Token | Hex | Role in the app |
|---|---|---|
| `surface` / `background` | `#121316` | Window canvas, header background |
| `surface-container-low` | `#1b1b1f` | Timer panel, status cards |
| `surface-container` | `#1f1f23` | Unused directly (available step of the ramp) |
| `surface-container-high` | `#292a2d` | Progress track and panel elevation |
| `surface-container-highest` / `surface-variant` | `#343538` | Deepest raised neutral step |
| `surface-bright` | `#38393c` | Unused directly |
| `surface-container-lowest` | `#0d0e11` | Unused directly |
| `on-surface` | `#e3e2e6` | Timer digits, wordmark, card labels/values, secondary and stepper button ink |
| `on-surface-variant` | `#e3beb9` | Eyebrow, round label, hint row, inactive card text, muted section hints |
| `outline-variant` | `#5b403d` | 1px structural borders: panel frame, header rule, band rules, inactive card borders, inactive pips |
| `outline` | `#aa8984` | Available for stronger outlines (not needed on the canonical screen) |

### Phase accents

Each phase supplies a container fill, an on-container ink for text placed on that fill, and a lighter tonal hover.

| Phase | Accent (fill / border / dot) | On-accent ink | Hover fill | Token names |
|---|---|---|---|---|
| **Focus** | `#fd5746` | `#5c0001` | `#ffb4a9` | `primary-container`, `on-primary-container`, `primary` |
| **Short Break** | `#1ba28b` | `#003028` | `#64dac1` | `secondary-container`, `on-secondary-container`, `secondary` |
| **Long Break** | `#698afc` | `#002171` | `#b6c4ff` | `tertiary-container`, `on-tertiary-container`, `tertiary` |

Pressed primary fill is derived by mixing the accent 25% toward its on-accent ink in dark themes, or 20% toward black in Light Paper so light on-accent ink keeps its contrast. Hover fills use the per-phase hover token; every base and hover pair is pinned at ≥4.5:1 contrast by a unit test.

### Theme palettes (v0.2.0)

Every theme supplies the same token roles (`Palette` in `view.blood`) so all views recolor live from one persisted selection. Hex values are implemented verbatim.

| Theme | `surface` | `surface_low` | `surface_high` | `surface_highest` | `field_bg` | `on_surface` | `on_surface_variant` | `outline_variant` |
|---|---|---|---|---|---|---|---|---|
| **Brutalist Dark** | `#121316` | `#1b1b1f` | `#292a2d` | `#343538` | `#121316` | `#e3e2e6` | `#e3beb9` | `#5b403d` |
| **Tokyo Night** | `#1a1b26` | `#24283b` | `#2f3549` | `#3b4261` | `#16161e` | `#c0caf5` | `#a9b1d6` | `#414868` |
| **Monochrome** | `#080808` | `#141414` | `#242424` | `#333333` | `#050505` | `#f5f5f5` | `#b8b8b8` | `#555555` |
| **Light Paper** | `#f4f1ea` | `#e8e2d4` | `#d8d0bf` | `#c8bfab` | `#fbf9f4` | `#1a1a1a` | `#524c40` | `#948a77` |

| Theme | Phase | Accent | On-accent | Hover |
|---|---|---|---|---|
| **Brutalist Dark** | Focus / Short Break / Long Break | `#fd5746` / `#1ba28b` / `#698afc` | `#5c0001` / `#003028` / `#002171` | `#ffb4a9` / `#64dac1` / `#b6c4ff` |
| **Tokyo Night** | Focus / Short Break / Long Break | `#f7768e` / `#73daca` / `#7aa2f7` | `#3a0d16` / `#06302c` / `#101d42` | `#ff9db0` / `#9be8e0` / `#a8c0ff` |
| **Monochrome** | Focus / Short Break / Long Break | `#f2f2f2` / `#d0d0d0` / `#a8a8a8` | `#000000` / `#000000` / `#000000` | `#ffffff` / `#e6e6e6` / `#c4c4c4` |
| **Light Paper** | Focus / Short Break / Long Break | `#b83a26` / `#2f6f5e` / `#2f5aa8` | `#fff8f4` / `#f2fbf7` / `#f4f7ff` | `#9a2f1e` / `#245a4c` / `#254a8e` |

### Semantic button tokens

Every theme also defines explicit button tokens so no control depends on the host window theme (Blood `ui` would otherwise fall back to its dark defaults when `Style.bg` is `.None`). Flat-button hover/pressed fills are derived by mixing the button's fill 12%/24% toward its own text ink; the ink stays unchanged. All fill/ink pairs below meet WCAG AA (≥4.5:1).

| Theme | `btn_secondary_bg` / `text` / `border` | `btn_primary_bg` / `text` | `stepper_bg` / `text` / `border` | `tab_inactive_bg` / `text` | `tab_active_bg` / `text` |
|---|---|---|---|---|---|
| **Brutalist Dark** | `#292a2d` / `#e3e2e6` / `#5b403d` | `#fd5746` / `#5c0001` | `#292a2d` / `#e3e2e6` / `#5b403d` | `#1b1b1f` / `#e3e2e6` | `#fd5746` / `#5c0001` |
| **Tokyo Night** | `#2f3549` / `#c0caf5` / `#414868` | `#f7768e` / `#3a0d16` | `#2f3549` / `#c0caf5` / `#414868` | `#24283b` / `#c0caf5` | `#f7768e` / `#3a0d16` |
| **Monochrome** | `#242424` / `#f5f5f5` / `#8a8a8a` | `#f2f2f2` / `#000000` | `#242424` / `#f5f5f5` / `#8a8a8a` | `#242424` / `#f5f5f5` | `#f2f2f2` / `#000000` |
| **Light Paper** | `#fbf9f4` / `#1a1a1a` / `#524c40` | `#b83a26` / `#fff8f4` | `#fbf9f4` / `#1a1a1a` / `#524c40` | `#fbf9f4` / `#1a1a1a` | `#b83a26` / `#fff8f4` |

Light Paper's inactive tabs, `RESET`, `SKIP PHASE`, `CLEAR LOG`, inactive ringtone buttons, `AUTO: OFF`, and `-`/`+` steppers all match the `25:00` duration field's light paper fill, dark ink, and crisp dark border. Accent fills with light on-accent ink are reserved for active/primary controls: the active phase/view tab, `START`/`PAUSE`, the selected ringtone, `AUTO: ON`, and the completion banner.

Theme swatch previews show five equal sharp bands drawn from the palette tokens: Brutalist Dark (`#121316`, `#1b1b1f`, `#fd5746`, `#1ba28b`, `#698afc`), Tokyo Night (`#1a1b26`, `#24283b`, `#f7768e`, `#73daca`, `#7aa2f7`), Monochrome (`#080808`, `#141414`, `#f2f2f2`, `#d0d0d0`, `#a8a8a8`), and Light Paper (`#f4f1ea`, `#e8e2d4`, `#b83a26`, `#2f6f5e`, `#2f5aa8`).

## 3. Typography

### Stitch type scale

| Style | Family | Size / line height | Weight | Tracking | Used for |
|---|---|---|---|---|---|
| `display-timer` | JetBrains Mono | 72 / 76px | 700 | -0.02em (-1.44px) | Countdown digits |
| `mono-time` | JetBrains Mono | 14 / 20px | 500 | 0 | Phase durations in status cards, stepper minutes, session times/durations |
| `headline-lg` | Space Grotesk | 32 / 38px | 700 | -0.01em | Stats summary card values (rendered in the monospace time face per the Stitch Stats screen) |
| `headline-md` | Space Grotesk | 24 / 30px | 600 | -0.01em | Reserved (not on this screen) |
| `headline-sm` | Space Grotesk | 18 / 24px | 600 | 0 (wordmark adds `tracking-widest` = +0.1em = 1.8px) | POMO wordmark |
| `body-md` | Inter | 14 / 20px | 400 | 0 | Reserved body copy |
| `body-sm` | Inter | 12 / 18px | 400 | 0 | Keyboard-shortcut hint |
| `label-lg` | Space Grotesk | 13 / 16px | 600 | +0.08em (1.04px) | Phase tabs, buttons, round label, card phase names |
| `label-sm` | Space Grotesk | 11 / 14px | 600 | +0.10em (1.1px) | Eyebrow phase title, completion banner hint, Settings section hints, ringtone buttons, theme names |
| Settings micro-labels | Space Grotesk | 10–12pt | 600 | +0.08–0.10em | Theme tile state tag (`ACTIVE` / `USE`), `PREVIEW`, auto-start toggle (`AUTO: OFF` / `AUTO: ON`), optional header `AUTO` indicator |

### Native font mapping (Blood `ui` on macOS)

The native `ui` library renders system faces; the Stitch web fonts are not bundled. Roles, sizes, weights, and tracking are preserved:

| Stitch face | Native face | `ui.FACE_*` |
|---|---|---|
| JetBrains Mono (timer, durations) | System monospace (SF Mono) with `tabular_digits: true` | `ui.FACE_MONO` |
| Space Grotesk (wordmark, labels, buttons) | System sans semibold | `ui.FACE_SEMIBOLD` |
| Inter (hint, body) | System sans regular | `ui.FACE_REGULAR` |

Letter spacing is set explicitly in points on `ui.Font.letter_spacing` (72pt timer → -1.44, label-lg → 1.04, label-sm → 1.1, wordmark → 1.8).

## 4. Spacing and layout

### Spacing scale

Stitch spacing tokens: `space-xs` 4px, `space-sm` 8px, `space-md` / `gutter` 16px, `space-lg` / `margin` 24px, `space-xl` 32px. The screen also uses Tailwind steps 6px (`gap-1.5`), 10px (`gap-2.5`), and 12px (`gap-3`/`p-3`).

| Step | px | Used for |
|---|---|---|
| — | 1 | Border / divider thickness |
| — | 6 | Gap between round pips |
| `space-sm` | 8 | Tab padding (block), eyebrow gap, top padding above the button row |
| — | 10 | Gap between status-card dot and label |
| — | 12 | Header padding block, brand gap, controls gap, round tracker gap, tab padding (inline) |
| `space-md` / `gutter` | 16 | Status-card padding, strip gap, compact outer page gutter (<820pt wide) |
| `space-lg` / `margin` | 24 | Minimum outer page gutter at ≥820pt, main and panel stack gaps |
| `space-xl` | 32 | Main padding block, timer panel padding, primary button inline padding |

### Window and page geometry (default 960 × 640 logical points)

The window is resizable with a **minimum content size of 720×640pt** (`SurfaceMode.Standard { min_w_pt: 720.0, min_h_pt: 640.0 }`) and a default size of 960×640pt. The native window theme matches the persisted palette (`ui.tokens.Theme.Light` for Light Paper, `Dark` otherwise).

- **Responsive gutter**: the content column is capped at **896pt** and centered. `page_side(width)` returns 16pt below 820pt width, otherwise `max(24, (width − 896) / 2)`. On wide monitors the gutter grows evenly so the 896pt column stays centered with balanced left/right padding (at 960pt it is 32pt; at 1440pt it is 272pt); at the 720pt minimum the 16pt gutter keeps the three phase cards and the seven-column ringtone row legible without overlap or clipping. Header, banner, view-switcher bar, and all three main views share this gutter so their left/right edges align.
- **Root**: vertical column, fills the window, background `surface` (`#121316`).
- **Header**: full width, `surface`, 1px bottom rule in `outline-variant`. Inline padding = shared page gutter; block padding is 28 top + 12 bottom. Content is a single row with equal flexible side slots, vertically centered on one baseline: brand (left-aligned in its slot) · phase tabs (centered on the window axis, Timer view only) · round tracker (right-aligned in its slot). The row reserves a constant 34pt content height (74pt including the title strip and bottom pad) in every view, so hiding the phase tabs on Stats/Settings never shifts the view switcher vertically.
  - The 28pt top pad is the native titlebar allowance: `ui.run` opens a standard macOS window with a transparent hidden titlebar and the traffic-light controls overlaid at top-left. The strip keeps the header interactive content clear of them.
- **Completion alert banner** (conditional): full-width, 40pt tall, 0px radius, directly below the header and above the view switcher band. Fill = the **upcoming phase's** accent from the active theme; ink = that phase's on-accent token. Inline padding = shared page gutter, content `space-between`: left uppercase message (label-lg 13pt semibold, tracking 1.04), right `CLICK TO DISMISS` hint (label-sm 11pt semibold, tracking 1.1). No border or shadow; edges touch the window sides. Clicking anywhere on the banner dismisses it.
- **View switcher band**: full-width `surface` band under the header rule (or under the alert banner when visible), bottom 1px `outline-variant` rule. Centered square segmented control (`TIMER` | `STATS` | `SETTINGS`), 1px `btn_secondary_border` frame, 1px dividers, three equal fixed 94pt segments with 12×8 padding and 32pt interior height (`34pt` frame, same as the phase tabs); labels are cap-trimmed and centered both axes. The bar shares the phase-tab bar's window centerline and stays fixed across Timer, Stats, and Settings. Active view: `tab_active_bg` fill with `tab_active_text` ink (focus accent / on-focus); inactive: explicit `tab_inactive_bg` fill with `tab_inactive_text` ink (never a transparent fallback); hover/pressed mix the inactive fill 12%/24% toward its ink. Clicking a tab selects that view; `Tab` cycles through the three views and `H` jumps to Stats.
- **Timer main**: fills remaining height, contents centered both axes, inline padding = shared page gutter; block padding 32 and 24pt panel-to-strip gap normally, tightened to 10pt block padding and 14pt gap while the 40pt completion banner is visible so the whole stack still fits inside 640pt. The content column is capped at **896pt** (`max-w-4xl`).
- **Stats main**: fills remaining height, contents top-aligned, inline padding = shared page gutter, top 20 / bottom 16. The content column is capped at **896pt**, with 16pt gap between the summary card row and the session log panel.
- **Settings main**: fills remaining height, contents top-aligned, inline padding = shared page gutter, top 16 / bottom 12. The content column is capped at **896pt**, with a 12pt vertical gap between three stacked square cards (theme, ringtone, auto-start).
- **Timer panel**: fills the 896pt content width, hugs content, background `surface-container-low`, 1px `outline-variant` border, 32pt padding, children centered horizontally, 24pt vertical gap.
- **Status strip**: 3 equal columns (`1fr 1fr 1fr`), 16pt gap, same 896pt width.

## 5. Components

### Header

| Element | Spec |
|---|---|
| Brand mark | 32×32 pomegranate logo (`assets/pomo-logo.png`; embedded 64×64 RGBA raster in `logo_data.blood`), centered vertically, 0px radius |
| Wordmark | `POMO`, headline-sm 18pt semibold, `on-surface`, tracking 1.8pt |
| Brand gap | 12pt, vertically centered |
| Phase tabs | 3 buttons in a 1px `btn_secondary_border` square frame; 1px dividers between them; label-proportioned widths from shared 12×8 padding, label-lg 13pt semibold, 0px radius, height 34pt (32pt interior), labels cap-trimmed and centered both axes |
| Active tab | Phase primary fill (`btn_primary_bg` for Focus, phase accent for breaks) and its on-accent ink |
| Inactive tab | Explicit `tab_inactive_bg` fill with `tab_inactive_text` ink; hover/pressed mix the fill 12%/24% toward its ink |
| Round label | `ROUND {n} / 4`, label-lg 13pt semibold, `on-surface-variant`, tracking 1.04pt |
| Round pips | 4 × 10×10 squares, 6pt gap (5pt at compact widths below 760pt); completed/current pip filled with the phase accent; remaining pips transparent with 1px `outline-variant` border |
| Auto-start indicator | Optional `AUTO` text label-sm 11pt semibold, current phase accent, tracking 1.1pt, placed immediately left of the round label when auto-start is ON (hidden when OFF); no pill or background. Header gaps tighten from 12/6pt to 8/5pt below 760pt so the tracker clears the centered tabs at 720pt |

Tabs are clickable and jump straight to that phase (paused at its full duration).

### Timer panel

| Element | Spec |
|---|---|
| Eyebrow | 8×8 accent square + 8pt gap + phase title (`FOCUS SESSION` / `SHORT BREAK` / `LONG BREAK`) in label-sm 11pt semibold, tracking 1.1pt, `on-surface-variant`, uppercase |
| Timer | `MM:SS`, display-timer 72pt monospace bold, line 76pt, tracking -1.44pt, `on-surface`, tabular digits, zero-padded |
| Progress bar | 448×6pt track (`max-w-md h-1.5`), `surface-container-high`, clipped, 0px radius; fill is the phase accent, 0px radius; **width = remaining ÷ phase duration** so the bar is full at the start of a phase and shrinks to empty at 00:00 |
| Controls row | 12pt gap, 8pt top padding above the row, buttons 44pt tall |
| Hint row | `SPACE start/pause · R reset · S skip` followed by `·` and the ghost action `RESET DEFAULTS (25/5/15)`, body-sm 12pt regular, `on-surface-variant`, centered below the controls. The reset action is a transparent text action (no button fill, only a click route) with `on-surface-variant` ink that brightens to `on-surface` on hover/press, 0px radius, with the same keyboard focus indicator. It restores durations to 25/5/15. |
| Completion flash | When a phase auto-completes at `00:00`, the panel's 1px border switches to the **next phase's** accent and the panel fill becomes `surface-container-low` mixed 20% toward that accent. The flash clears on the next user interaction or after ~1.2s via a scheduled `ClearFlash(token)`, whichever comes first. A newer completion increments the token so an older clear timer cannot cancel it. The full-width completion alert banner described above appears at the same moment and is not removed by `ClearFlash`. |

### Button hierarchy

All button labels are label-lg (13pt semibold, tracking 1.04pt, centered, uppercase), 0px radius, 1px border or borderless per variant.

| Priority | Button | Fill | Border | Ink | Hover | Pressed | Padding |
|---|---|---|---|---|---|---|---|
| Primary | **START** / **PAUSE** | Phase primary (`btn_primary_bg` for Focus, phase accent for breaks) | none | `btn_primary_text` / phase on-accent | Phase hover token (`focus_hover` / `short_hover` / `long_hover`) | Accent mixed 25% toward on-accent (20% toward black in Light Paper) | 32×12 |
| Secondary | **RESET** | `btn_secondary_bg` | 1px `btn_secondary_border` | `btn_secondary_text` | Fill mixed 12% toward ink | Fill mixed 24% toward ink | 24×12 |
| Tertiary | **SKIP PHASE** | `btn_secondary_bg` | 1px `btn_secondary_border` | `btn_secondary_text` | Fill mixed 12% toward ink | Fill mixed 24% toward ink | 24×12 |

Only one control is accented at a time: the primary action. RESET and SKIP PHASE use the elevated secondary token pair so they recede against the panel while always keeping explicit high-contrast fill, ink, and border in every theme (in Light Paper: paper `#fbf9f4` fill, `#1a1a1a` ink, `#524c40` border).

### Bottom status strip (interactive duration cards)

Three equal 0px-radius cards, background `surface-container-low`, 16pt padding, 12pt vertical gap between two rows:

- **Top row**: left group = 10×10 accent dot (phase color, always phase-specific regardless of active state) + 10pt gap + phase name (`FOCUS`, `SHORT BREAK`, `LONG BREAK`) in label-lg 13pt semibold; right = compact 72×28 editable `MM:SS` field (`25:00`, `05:00`, `15:00`) in mono-time 14pt monospace, tabular digits, `field_bg` fill, 1px `btn_secondary_border` hairline border, 0px radius, and a phase-accent focus border/caret. Edit applies on Enter or blur; invalid text reverts to the previous valid `MM:SS`.
- **Stepper row** (right-aligned, 8pt gap): 28×28 square `-` button · `{n} MIN` label in mono-time 14pt tabular digits · 28×28 square `+` button. Each click changes that phase's duration by 1 minute (60 seconds) within bounds. Stepper buttons use the `stepper_bg` / `stepper_text` / `stepper_border` tokens (matching the `25:00` field: light paper fill with dark ink and crisp dark border in Light Paper), hover/pressed mixing the fill 12%/24% toward its ink, 0px radius, and keyboard focus ring.
- **Bounds**: Focus `00:10..=120:00`; Short Break and Long Break `00:10..=60:00`. Editable values clamp to these bounds; invalid text reverts. Committed values are stored as total seconds.
- **Active card**: 1px border in that phase's accent; label and time in `on-surface`.
- **Inactive card**: 1px border in `outline-variant`; label and time in `on-surface-variant`.
- **Active-phase adjustment**: when the adjusted or committed phase is the active phase and the timer is **paused**, `seconds_left` updates immediately to the new full duration in seconds. While running, the configured duration changes but the countdown keeps its current remaining seconds; `RESET` later jumps to the new configured duration. Adjusting an inactive phase never changes the timer's remaining time.

### Stats view components

- **Summary row**: 3 equal `1fr` cards, 16pt gap, 112pt tall, `surface-container-low`, 1px `outline-variant` border, 16pt padding, 0px radius. Each card has a 10×10 accent square beside an 11pt semibold uppercase label, and a 30pt monospace tabular value:
  1. Coral square (`#fd5746`) + `FOCUS SESSIONS` → number of completed Focus sessions **today**.
  2. Teal square (`#1ba28b`) + `FOCUSED TODAY` → total focus minutes today formatted like `1h 40m` (`25m` under an hour; `2h`/`2h 30m` otherwise).
  3. Blue square (`#698afc`) + `DAY STREAK` → current consecutive-day streak as `{n} DAYS` (`1 DAY` singular), with a right-aligned 11pt footer `TODAY: ACTIVE` when today has a completed Focus session, else `TODAY: PENDING`.
- **Session log panel**: fills the 896pt content width, `surface-container-low`, 1px `outline-variant` border, 20pt padding, 0px radius.
  - Header row: left title `RECENT SESSIONS` (label-lg 13pt semibold `on-surface`); right group = muted `TODAY` label-sm + outlined `CLEAR LOG` button (28pt tall, inline padding 12, `btn_secondary_bg` fill, `btn_secondary_text` ink, 1px `btn_secondary_border`, hover/pressed mixed toward ink, 0px radius).
  - `CLEAR LOG` is two-click: the first click arms confirmation, changes the label to `CONFIRM CLEAR?` and switches the 2px border to the coral accent while keeping the secondary ink; a second click clears the persisted log. Any other user interaction or leaving the Stats view disarms it. Clicking when the log is empty does nothing.
  - Rows: newest first, up to the five most recent completed sessions, separated by 1pt `outline-variant` rules. Each row is `space-between` with left group = `HH:MM` 24-hour local time (mono-time 14pt `on-surface`) + 10×10 phase accent square + phase label (`FOCUS` etc., label-lg `on-surface-variant`); right group = `{n} MIN` duration (mono-time 14pt `on-surface`) + date tag (`TODAY` when the session is from today, otherwise `MMM DD`, label-sm `on-surface-variant`).
  - Empty state: a single muted label `NO COMPLETED SESSIONS YET` in place of rows.
- **Day/date rules**: a completed Focus session records the local calendar day (`day` number from epoch), local minute of day, phase type (`Focus`), and duration in minutes. Today's session count and focused total filter by `day == today`. Current streak counts consecutive distinct days with at least one Focus session, ending today when today is active, or ending yesterday when today has no session yet (a streak is not broken until the day ends).

### Settings view components

All three cards share: `surface-container-low` fill, 1px `outline-variant` border, 16pt padding, 0px radius. Card headers use a 13pt semibold `on-surface` title on the left and an 11pt semibold `on-surface-variant` hint on the right.

- **Theme card (`THEME` / `PALETTE APPLIES TO EVERY VIEW`)**:
  - Four equal `1fr` tiles in one row with 12pt gaps: `BRUTALIST DARK`, `TOKYO NIGHT`, `MONOCHROME`, `LIGHT PAPER`.
  - Each tile is a square clickable card with 10pt padding and 8pt gap: a 28pt-tall clipped swatch strip split into five equal sharp bands (theme swatches above), and a meta row with the uppercase 11pt semibold name (tracking 0.8pt) on the left and a 10pt semibold tracking-0.8pt state tag on the right.
  - Active tile: 2px border in the active theme's focus accent, `btn_secondary_bg` fill, `ACTIVE` tag in the focus accent. Inactive tile: 1px `btn_secondary_border` border, `surface` fill, muted `USE` tag. Hover/pressed use the secondary fill mixed 12%/24% toward its ink. The five-band swatch has a 1px `btn_secondary_border` frame. Clicking anywhere on the tile selects that theme immediately across every view and persists it.
- **Notification ringtone card (`NOTIFICATION RINGTONE` / `PLAYS ON PHASE COMPLETION`)**:
  - One row: six equal `1fr` selectable buttons (`GLASS`, `PING`, `HERO`, `SUBMARINE`, `BASSO`, `MUTE`) followed by a fixed 112pt `PREVIEW` button, 8pt gaps, all 36pt tall, 0px radius.
  - Ringtone button labels are 11pt semibold, tracking 0.9pt, centered both axes with cap-height trimming and 10pt block padding. Active selection: 2px focus-accent border, `btn_primary_bg` fill, `btn_primary_text` ink. Inactive: 1px `btn_secondary_border`, `btn_secondary_bg` fill, `btn_secondary_text` ink; hover/pressed mix the fill 12%/24% toward its ink.
  - `PREVIEW` uses the secondary button fill/ink with a 1px focus-accent border, cap-trimmed 11pt semibold tracking 1.0pt centered both axes, hover/pressed mixed toward its ink; it plays the currently selected ringtone immediately without changing the selection. `MUTE` is silent.
  - Ringtone choices map to macOS system sounds under `/System/Library/Sounds/`: Glass `Glass.aiff`, Ping `Ping.aiff`, Hero `Hero.aiff`, Submarine `Submarine.aiff`, Basso `Basso.aiff`; Mute has no sound path.
- **Auto-start card (`AUTO-START`)**:
  - Single row: left column with 13pt semibold `AUTO-START` title and 11pt `WHEN ON, COMPLETING A PHASE STARTS THE NEXT COUNTDOWN` helper in `on-surface-variant`; right-aligned 132×36 square toggle button.
  - Toggle label is `AUTO: OFF` when off and `AUTO: ON` when on (12pt semibold, tracking 1.0pt, cap-trimmed and centered both axes with 10pt block padding). ON: `btn_primary_bg` fill with `btn_primary_text` ink and 1px focus-accent border; hover uses the focus hover token, pressed the focus pressed fill. OFF: `btn_secondary_bg` fill with `btn_secondary_text` ink and 1px `btn_secondary_border`; hover/pressed mix the fill 12%/24% toward its ink. Clicking flips the setting immediately and persists it.

## 6. Phase states

| State | Eyebrow | Timer starts at | Accent | Round behavior |
|---|---|---|---|---|
| Focus | `FOCUS SESSION` | 25:00 (1500s) | `#fd5746` | Current round, 1–4 |
| Short Break | `SHORT BREAK` | 05:00 (300s) | `#1ba28b` | Follows Focus rounds 1–3; completing it increments the round |
| Long Break | `LONG BREAK` | 15:00 (900s) | `#698afc` | Follows Focus round 4; completing it restarts at Focus round 1 |

All three screens in Stitch use the same layout; only the accent tokens, the eyebrow, the timer value, the active tab, the active card, and the filled pips change. With themes, every token above resolves through the active theme's `Palette`.

## 7. Interaction model

- **START / PAUSE** (`Toggle`): starts or pauses the countdown. The primary button label reads `START` while paused and `PAUSE` while running. While running the timer ticks once per second; pausing preserves the remaining time.
- **RESET** (`Reset`): restores the current phase's full duration and pauses. It does not change phase or round.
- **SKIP PHASE** (`Skip`): immediately advances through the Pomodoro cycle (Focus → Short Break → Focus → … → Long Break after round 4 → Focus round 1), landing paused at the next phase's full duration.
- **Phase tabs** (`Select(Phase)`): jump to Focus, Short Break, or Long Break, paused at full duration. Picking Long Break shows round 4; leaving Long Break for Focus starts a new cycle at round 1; picking Short Break from Focus keeps the current round.
- **Auto-transition**: when the countdown reaches 00:00 the next phase is loaded at full duration with the round advanced per the cycle above. With auto-start OFF (default) the next phase is paused and waits for `Space`/`START`. With auto-start ON the next phase begins counting down immediately under a fresh run token, and the completion alert banner remains until the next user action or dismissal.
- **Stale ticks**: each start increments a run token; ticks carry that token and are ignored unless the timer is still running under the same token, preventing double-speed ticks after pause/reset/skip/transition.
- **Duration fields** (`DurationInput(Phase, text)`, `CommitDuration(Phase)`): edit a phase's `MM:SS` draft, commit on Enter or blur with strict parsing and clamping (`00:10` minimum; `120:00` Focus maximum; `60:00` break maximum), and revert invalid text to the previous valid time. Active paused phases update `seconds_left` immediately; running phases keep their remaining time. Switching views commits live drafts.
- **Duration steppers** (`Adjust(Phase, ±1)`): change one phase's duration by ±60 seconds within its bounds; update `seconds_left` immediately only when that phase is active and paused (see Bottom status strip). `ResetDurations` restores 25:00 / 05:00 / 15:00 (same paused-active rule) and clears drafts.
- **Completion alert**: reaching `00:00` via a live tick (not `SKIP`) advances as above, sets the panel flash and the full-width in-app banner to the next phase's accent, schedules `ClearFlash(token)` ~1.2s later, plays the selected completion ringtone (unless `Mute`) and posts a macOS Notification Center banner through the isolated effects layer. Sound/notification failures are ignored. Banner click sends `DismissBanner`; any other user action also clears it, while `ClearFlash` only clears the panel flash. Only Focus completions are appended to the session log and saved; break completions still alert but are not logged. When auto-start is ON, the same completion schedules the next phase's first 1-second tick under the new run token.
- **View switching** (`SetView`, `CycleView`): the `TIMER` | `STATS` | `SETTINGS` segmented control switches the main view. `H` (lowercase or Shift+uppercase) jumps to Stats; `Tab` cycles Timer → Stats → Settings → Timer. Phase tabs only exist in the Timer view; the round tracker and optional `AUTO` indicator stay in the header. Switching to Stats refreshes the local "today" boundary. Switching views commits any live duration drafts and disarms clear confirmation.
- **Settings actions** (`SetTheme`, `SetRingtone`, `ToggleAutoStart`, `PreviewRingtone`): theme, ringtone, and auto-start changes update `state.settings`, clear transient flash/banner/confirmation state, and persist via `Effects.save_settings`. `PreviewRingtone` requests an immediate background playback of the current selection (`Mute` is a no-op).
- **Clear log** (`ClearLog`): first click arms `clear_armed` (button shows `CONFIRM CLEAR?`), second click empties the session list and persists the empty log. Any other interaction or view change disarms it.
- **Keyboard**: `Space` toggles start/pause; `R` resets; `S` skips; `H` jumps to Stats; `Tab` cycles Timer → Stats → Settings → Timer. Bindings match modifiers exactly, so `Shift+R`, `Shift+S`, and `Shift+H` are bound separately alongside unmodified lowercase keys.
- **Hover/pressed feedback**: color-only (explicit token fill mixes); no size, radius, or shadow animation.

## 7b. Persistence and effects boundary

- `state.blood` stays purely deterministic: no clock, filesystem, process, or UI imports. `update(move State, Msg) -> State` handles timer, duration, view, settings, clear-confirm, flash, banner, and session-log transitions; pure helpers compute `Session` recording, today totals, duration/clock formatting, day tags, streak, theme/ringtone labels and keys, sound paths, and banner text.
- `effects.blood` declares the `Effects` service (`now`, `load_log`, `save_log`, `load_settings`, `save_settings`, `preview_ringtone`, `alert(completed, next, ringtone)`) with:
  - `Effects.Live`: local date/time from `std.sys.Clock` + `std.time.local`; JSON session log (`{"version":1,"sessions":[…]}`) at `$HOME/Library/Application Support/pomo-app/sessions.json`; JSON settings envelope (`{"version":1,"settings":{"theme":…,"ringtone":…,"auto_start":…}}`) at `$HOME/Library/Application Support/pomo-app/settings.json` (directory created on save; missing/corrupt files fall back to log = empty / settings = defaults). Sound and notification use background `/bin/sh` commands so the UI thread never blocks: `preview_ringtone` runs `/usr/bin/afplay /System/Library/Sounds/<Name>.aiff` for the selected sound (no-op for Mute); `alert` plays the selected sound (fallback `osascript -e 'beep'`) and posts an `osascript` `display notification` for the completed/next phase. `Mute` skips the sound, including the beep fallback. Every failure is swallowed.
  - `Effects.Quiet`: deterministic no-op/test layer (`now -> (0, 0)`, defaults/empty data, no files or sound).
- `main.blood` provides `std.sys.Host`, `Effects.Live`, and `ui.WindowHost`, loads the session log, persisted settings, and today's day before opening the window, and runs the event loop. `view.on` is the only glue that calls `Effects` when a tick completes a phase (with the selected ringtone), when Stats opens, when settings change, when preview is requested, when a Focus session is recorded, or when the log is cleared; it schedules ticks and `ClearFlash` through `ui.Cmds`.

## 8. Native window notes and deviations from Stitch

- **Window chrome**: `main.blood` opens a standard `SurfaceMode.Standard` macOS window (default 960×640, minimum 720×640 via `min_w_pt`/`min_h_pt`) with a transparent full-size content view and hidden title, so the app paints edge-to-edge, uploads the embedded pomegranate logo as the header brand image, and runs the event loop through `Window.run_with`. The window's native theme matches the persisted palette (`Light` for Light Paper, `Dark` otherwise). The native traffic-light buttons overlay the top-left corner; the header reserves a 28pt top strip for them. A truly borderless window is not available through `ui`; `SurfaceMode.FloatingPanel`/`OverlayHud` exist in `ui.app.Runner` but are non-key panels without normal window dragging, so they are intentionally not used. The reserved strip is the only layout deviation from the Stitch canvas.
- **Logo and macOS bundle**: the attached pomegranate artwork is the app's brand mark. `assets/pomo-logo.png` is the source; `assets/AppIcon-1024.png` is the square transparent master used to generate `AppIcon.icns`. `scripts/package-macos.sh` builds the release binary (`blood build --release`), assembles `dist/Pomo.app` (bundle id `com.lordmodh.pomo`, version `0.2.0`, minimum macOS 15.0, executable `pomo`), ad-hoc signs it, and wraps it into `dist/Pomo-macOS-arm64.dmg` and `dist/Pomo-macOS-arm64.zip`. The DMG also includes an `/Applications` symlink for drag-to-install. `Casks/pomo.rb` points Homebrew at the `v0.2.0` DMG with its SHA-256.
- **Fonts**: native system faces stand in for JetBrains Mono, Space Grotesk, and Inter (see §3). Sizes, weights, tracking, casing, and tabular digits match.
- **Hover/pressed states**: Stitch shows hover styling and a focus ring; the native app implements hover and pressed fills/ink from the same tokens and lets `ui` draw its focus indicator. No visible outline is added to idle controls.
- **Resizing**: the default window is the designed 960×640 and the minimum is 720×640. The layout is responsive in width: the panel, strip, stats cards, settings cards, and log stay capped at 896pt and centered while the shared `page_side` gutter tightens to 16pt on compact windows and grows symmetrically on wide monitors. The header brand, centered phase tabs, and round tracker stay aligned on one vertical baseline without collisions; below 760pt the header gaps and round-tracker gaps tighten so the phase tabs remain centered with AUTO visible at 720pt. The phase and view tab bars share the window centerline, view segments stay equal-width and fixed across Timer/Stats/Settings, and the 448×6 progress bar keeps its designed width inside the centered panel. Headless tests cover 720×640, 800×640, 960×640, and 1440×900 across Timer, Stats, Settings, and the completion banner.
- **Stitch Stats/Settings header**: the generated Stats and Settings screens kept the phase tabs in the header; the native app hides phase tabs outside the Timer view so they remain part of the Timer view only, while the round tracker (and optional `AUTO` indicator) stays in the header. The `TIMER | STATS | SETTINGS` band matches the updated Stitch timer screen and is shown on all views.
- **Completion banner**: the Stitch timer variant shows the banner directly below the header above the view switcher; the native app implements it as a 40pt full-width row that appears only after a completion. `AUTO` appears as a compact text indicator beside the round tracker only when auto-start is enabled.
- **Session list length**: the Stats log shows the five most recent completed sessions to fit the 720×640 minimum window without scrolling; the full history remains in the state and JSON file and drives all-time day/streak calculations.

## 9. Implementation map

| File | Responsibility |
|---|---|
| `state.blood` | Pure state machine and session-log logic: `Phase`, `View`, `Theme`, `Ringtone`, `Settings`, `Session`, `Msg`, `State`, durations/bounds, `update`, auto-start transitions, banner text/state, `record_focus`, today totals, streak, formatting — no UI, clock, filesystem, or process imports |
| `effects.blood` | Isolated side-effect service (`Effects.Live` JSON log + settings persistence, ringtone preview, alert playback/notification; `Effects.Quiet` test layer) |
| `view.blood` | Theme palettes, design tokens, layout, components, settings view, completion banner, shortcuts, tick scheduling, flash timer, and effects glue (`draw`, `on`) |
| `logo_data.blood` | Embedded 64×64 RGBA raster of `assets/pomo-logo.png` (zlib + hex) decoded by `logo_rgba` for the header brand image |
| `main.blood` | Provides host services + `Effects.Live`, loads the log and settings, uploads the logo, and runs the native 960×640 window (minimum 720×640, theme matched to the palette) via `ui.Window.open` + `Window.run_with` |
| `state_tests.blood` | Deterministic state-machine, stepper/clamp, log/totals/streak, view, theme/ringtone/settings, auto-start, banner, and alert tests |
| `app_tests.blood` | Headless `ui` tests: logo raster, draw at 960×640, geometry, tab centering/alignment stability, cap-trimmed centered button labels, clicks, steppers, view switcher/cycle, Settings controls, themes, banner, keyboard, redraws, alert/auto-start scheduling, WCAG button-token contrast, window minimum/theme, and responsive layout at 720/800/960/1440pt |
| `effects_tests.blood` | Session-log and settings JSON envelope round-trip, live settings persistence, and corrupt-file recovery tests |
| `assets/pomo-logo.png`, `assets/AppIcon-1024.png` | Source pomegranate logo and square 1024px transparent app-icon master |
| `scripts/package-macos.sh` | Builds release binary, assembles/signs `dist/Pomo.app` with `Info.plist` + `AppIcon.icns`, creates `.dmg` and `.zip` |
| `Casks/pomo.rb` | Homebrew Cask pointing at the `v0.2.0` macOS DMG with its SHA-256 |
| `DESIGN.md` | This specification |
