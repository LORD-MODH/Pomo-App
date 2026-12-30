# POMO — Design Specification

Source of truth: the Stitch project **"Pomo — Native Pomodoro Timer"** (`projects/17336759627451373167`), design system asset **POMO** (`assets/84a9bef7b46a471fb154d94d9fa15163`).

The design system was used to generate the original 960×640 desktop screens — **Focus**, **Short Break**, and **Long Break** — and has been extended with updated timer screens (inline duration steppers on the phase cards plus a `RESET DEFAULTS (25/5/15)` ghost action) and a new **Stats** screen (top-level `TIMER | STATS` segmented switcher, three summary cards, and a recent-session log with a two-click `CLEAR LOG`). The native Blood app reproduces the canonical timer layout at 960×640, applies the same token swap per phase, and adds the `STATS` view, editable `MM:SS` duration fields and steppers, and completion alert described below.

Stitch screen/file references for the updated design:

- Timer screens (steppers + reset link): Focus screen `c1b61301839d4aab80e7f5ea55c66ef2` (HTML `files/7070137b80414d68998517908c53d193`), Short Break `1f2e7d8dfd384bea8298cfee31980bf3` (HTML `files/af8edeffe4134dd5b356e989702d764e`), Long Break `98b094ab2bcb46afa46d95f2f8e168b6` (HTML `files/c9565c125b69414c9fcf039b394392b8`).
- Stats screen: `3a38e5c023f646138bf635c4ac8e6df5` (HTML `files/d4cbde71a13e4079a29d0d14d149182b`).

## 1. Design principles

1. **Strictly square geometry.** Every window, panel, card, button, input, tab, pip, indicator, and progress bar has **0px corner radius**. There are no circles, pills, capsules, or squircles anywhere. The app enforces this with a shared base style (`square_base()` = `radius 0.0`, `CornerShape.Sharp`) spread into every style, and a unit test pins it.
2. **Dark, quiet surface ramp.** A near-black neutral canvas (`#121316`) holds one raised timer panel and one status strip; a single phase accent at a time carries hierarchy.
3. **One accent per phase.** Focus = warm red/coral, Short Break = teal, Long Break = periwinkle blue. The accent drives the active tab, eyebrow dot, timer progress fill, primary button, active status-card border, and filled round pips.
4. **Mono time, tracked labels.** Time is set in a monospace display face with tabular digits; all labels and buttons are uppercase, semibold, and letter-spaced.
5. **Flat, bordered depth.** No drop shadows or gradients. Elevation is expressed only by surface tone and a 1px `outline-variant` border.
6. **Quiet completion feedback.** When a phase reaches `00:00`, the timer panel briefly tints and outlines itself in the **next phase's** accent (so the eye reads where the timer is going), then returns to rest. No motion, bounce, or shadow is used; sound and notification are separate, graceful-failure effects.
7. **One top-level switch.** `TIMER` and `STATS` are a single square segmented control in its own full-width band under the header. Phase tabs remain inside the Timer view; the Stats view replaces the Timer main area while keeping the brand and round tracker in the header.

## 2. Color tokens

All values below are the Stitch "POMO" design-system tokens. They are implemented verbatim in `view.blood`.

### Neutral surfaces and ink

| Token | Hex | Role in the app |
|---|---|---|
| `surface` / `background` | `#121316` | Window canvas, header background |
| `surface-container-low` | `#1b1b1f` | Timer panel, status cards |
| `surface-container` | `#1f1f23` | Unused directly (available step of the ramp) |
| `surface-container-high` | `#292a2d` | Progress track, hover fill for outlined buttons and inactive tabs |
| `surface-container-highest` / `surface-variant` | `#343538` | Pressed fill for outlined buttons and inactive tabs |
| `surface-bright` | `#38393c` | Unused directly |
| `surface-container-lowest` | `#0d0e11` | Unused directly |
| `on-surface` | `#e3e2e6` | Timer digits, wordmark, active card text, RESET label and hover text |
| `on-surface-variant` | `#e3beb9` | Eyebrow, round label, inactive tabs, hint, muted SKIP PHASE label and inactive card text |
| `outline-variant` | `#5b403d` | 1px borders: panel frame, header rule, tab frame and dividers, button outlines, inactive pips, progress track is `#292a2d` |
| `outline` | `#aa8984` | Available for stronger outlines (not needed on the canonical screen) |

### Phase accents

Each phase supplies a container fill, an on-container ink for text placed on that fill, and a lighter tonal hover.

| Phase | Accent (fill / border / dot) | On-accent ink | Hover fill | Token names |
|---|---|---|---|---|
| **Focus** | `#fd5746` | `#5c0001` | `#ffb4a9` | `primary-container`, `on-primary-container`, `primary` |
| **Short Break** | `#1ba28b` | `#003028` | `#64dac1` | `secondary-container`, `on-secondary-container`, `secondary` |
| **Long Break** | `#698afc` | `#002171` | `#b6c4ff` | `tertiary-container`, `on-tertiary-container`, `tertiary` |

Pressed primary fill is derived by mixing the accent 25% toward its on-accent ink (the accent is not allowed to jump hue when pressed).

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
| `label-sm` | Space Grotesk | 11 / 14px | 600 | +0.10em (1.1px) | Eyebrow phase title |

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
| `space-sm` | 8 | Eyebrow gap, top padding above the button row |
| — | 10 | Gap between status-card dot and label |
| — | 12 | Header padding block, brand gap, controls gap, round tracker gap |
| `space-md` / `gutter` | 16 | Tab padding (inline), status-card padding, strip gap, outer page gutter |
| `space-lg` / `margin` | 24 | Header padding inline, main padding inline, main and panel stack gaps |
| `space-xl` | 32 | Main padding block, timer panel padding, primary button inline padding |

### Window and page geometry (960 × 640 logical points)

- **Root**: vertical column, fills the 960×640 window, background `surface` (`#121316`).
- **Header**: full width, `surface`, 1px bottom rule in `outline-variant`. Inline padding 24; block padding is 28 top + 12 bottom. Content is a single row with `space-between`: brand (left) · phase tabs (center) · round tracker (right).
  - The 28pt top pad is the native titlebar allowance: `ui.run` opens a standard macOS window with a transparent hidden titlebar and the traffic-light controls overlaid at top-left. The strip keeps the header interactive content clear of them.
- **View switcher band**: full-width `surface` band under the header rule, bottom 1px `outline-variant` rule. Centered square segmented control (`TIMER` | `STATS`), 1px `outline-variant` frame, 1px dividers, each tab padding 24×8 and 32pt interior height (`34pt` frame, same as the phase tabs). Active view: coral `primary-container` (`#fd5746`) fill with `on-primary-container` ink; inactive: transparent, `on-surface-variant` ink, hover `surface-container-high`, pressed `surface-container-highest`. Clicking a tab selects that view; `H` or `Tab` toggles between them.
- **Timer main**: fills remaining height, contents centered both axes, inline padding 24, block padding 32. The content column is capped at **896pt** (`max-w-4xl`), with 24pt gap between the timer panel and the status strip.
- **Stats main**: fills remaining height, contents top-aligned, inline padding 24, top 20 / bottom 16. The content column is capped at **896pt**, with 16pt gap between the summary card row and the session log panel.
- **Timer panel**: fills the 896pt content width, hugs content, background `surface-container-low`, 1px `outline-variant` border, 32pt padding, children centered horizontally, 24pt vertical gap.
- **Status strip**: 3 equal columns (`1fr 1fr 1fr`), 16pt gap, same 896pt width.

## 5. Components

### Header

| Element | Spec |
|---|---|
| Brand mark | 32×32 pomegranate logo (`assets/pomo-logo.png`; embedded 64×64 RGBA raster in `logo_data.blood`), centered vertically, 0px radius |
| Wordmark | `POMO`, headline-sm 18pt semibold, `on-surface`, tracking 1.8pt |
| Brand gap | 12pt, vertically centered |
| Phase tabs | 3 buttons in a 1px `outline-variant` square frame; 1px dividers between them; each tab padding 16×8, label-lg 13pt semibold, 0px radius, height 34pt (32pt interior) |
| Active tab | Accent fill, on-accent ink (`#5c0001` / `#003028` / `#002171`) |
| Inactive tab | Transparent, `on-surface-variant` ink; hover: `surface-container-high` fill, `on-surface` ink; pressed: `surface-container-highest` |
| Round label | `ROUND {n} / 4`, label-lg 13pt semibold, `on-surface-variant`, tracking 1.04pt |
| Round pips | 4 × 10×10 squares, 6pt gap; completed/current pip filled with the phase accent; remaining pips transparent with 1px `outline-variant` border |

Tabs are clickable and jump straight to that phase (paused at its full duration).

### Timer panel

| Element | Spec |
|---|---|
| Eyebrow | 8×8 accent square + 8pt gap + phase title (`FOCUS SESSION` / `SHORT BREAK` / `LONG BREAK`) in label-sm 11pt semibold, tracking 1.1pt, `on-surface-variant`, uppercase |
| Timer | `MM:SS`, display-timer 72pt monospace bold, line 76pt, tracking -1.44pt, `on-surface`, tabular digits, zero-padded |
| Progress bar | 448×6pt track (`max-w-md h-1.5`), `surface-container-high`, clipped, 0px radius; fill is the phase accent, 0px radius; **width = remaining ÷ phase duration** so the bar is full at the start of a phase and shrinks to empty at 00:00 |
| Controls row | 12pt gap, 8pt top padding above the row, buttons 44pt tall |
| Hint row | `SPACE start/pause · R reset · S skip` followed by `·` and the ghost action `RESET DEFAULTS (25/5/15)`, body-sm 12pt regular, `on-surface-variant`, centered below the controls. The reset action is a transparent text action (no button fill, only a click route) with `on-surface-variant` ink that brightens to `on-surface` on hover/press, 0px radius, with the same keyboard focus indicator. It restores durations to 25/5/15. |
| Completion flash | When a phase auto-completes at `00:00`, the panel's 1px border switches to the **next phase's** accent and the panel fill becomes `surface-container-low` mixed 20% toward that accent. The flash clears on the next user interaction or after ~1.2s via a scheduled `ClearFlash(token)`, whichever comes first. A newer completion increments the token so an older clear timer cannot cancel it. |

### Button hierarchy

All button labels are label-lg (13pt semibold, tracking 1.04pt, centered, uppercase), 0px radius, 1px border or borderless per variant.

| Priority | Button | Fill | Border | Ink | Hover | Pressed | Padding |
|---|---|---|---|---|---|---|---|
| Primary | **START** / **PAUSE** | Phase accent | none | On-accent (`#5c0001` / `#003028` / `#002171`) | Phase hover token (`#ffb4a9` / `#64dac1` / `#b6c4ff`) | Accent mixed 25% toward on-accent | 32×12 |
| Secondary | **RESET** | Transparent | 1px `outline-variant` | `on-surface` | `surface-container-high` fill, `on-surface` ink | `surface-container-highest` | 24×12 |
| Tertiary | **SKIP PHASE** | Transparent | 1px `outline-variant` | `on-surface-variant` | `surface-container-high` fill, `on-surface` ink | `surface-container-highest`, `on-surface` ink | 24×12 |

Only one control is accented at a time: the primary action. RESET and SKIP PHASE stay flat and transparent so they recede against the panel.

### Bottom status strip (interactive duration cards)

Three equal 0px-radius cards, background `surface-container-low`, 16pt padding, 12pt vertical gap between two rows:

- **Top row**: left group = 10×10 accent dot (phase color, always phase-specific regardless of active state) + 10pt gap + phase name (`FOCUS`, `SHORT BREAK`, `LONG BREAK`) in label-lg 13pt semibold; right = compact 72×28 editable `MM:SS` field (`25:00`, `05:00`, `15:00`) in mono-time 14pt monospace, tabular digits, `surface` fill, 1px `outline-variant` hairline border, 0px radius, and a phase-accent focus border/caret. Edit applies on Enter or blur; invalid text reverts to the previous valid `MM:SS`.
- **Stepper row** (right-aligned, 8pt gap): 28×28 square `-` button · `{n} MIN` label in mono-time 14pt tabular digits · 28×28 square `+` button. Each click changes that phase's duration by 1 minute (60 seconds) within bounds. Stepper buttons are transparent with a 1px `outline-variant` border, `on-surface` glyph, hover `surface-container-high`, pressed `surface-container-highest`, 0px radius, and keyboard focus ring.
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
  - Header row: left title `RECENT SESSIONS` (label-lg 13pt semibold `on-surface`); right group = muted `TODAY` label-sm + outlined `CLEAR LOG` button (28pt tall, inline padding 12, 1px `outline-variant`, transparent fill, `on-surface-variant` ink, hover `surface-container-high`/`on-surface`, 0px radius).
  - `CLEAR LOG` is two-click: the first click arms confirmation, changes the label to `CONFIRM CLEAR?` and switches the border/ink to the coral accent; a second click clears the persisted log. Any other user interaction or leaving the Stats view disarms it. Clicking when the log is empty does nothing.
  - Rows: newest first, up to the five most recent completed sessions, separated by 1pt `outline-variant` rules. Each row is `space-between` with left group = `HH:MM` 24-hour local time (mono-time 14pt `on-surface`) + 10×10 phase accent square + phase label (`FOCUS` etc., label-lg `on-surface-variant`); right group = `{n} MIN` duration (mono-time 14pt `on-surface`) + date tag (`TODAY` when the session is from today, otherwise `MMM DD`, label-sm `on-surface-variant`).
  - Empty state: a single muted label `NO COMPLETED SESSIONS YET` in place of rows.
- **Day/date rules**: a completed Focus session records the local calendar day (`day` number from epoch), local minute of day, phase type (`Focus`), and duration in minutes. Today's session count and focused total filter by `day == today`. Current streak counts consecutive distinct days with at least one Focus session, ending today when today is active, or ending yesterday when today has no session yet (a streak is not broken until the day ends).

## 6. Phase states

| State | Eyebrow | Timer starts at | Accent | Round behavior |
|---|---|---|---|---|
| Focus | `FOCUS SESSION` | 25:00 (1500s) | `#fd5746` | Current round, 1–4 |
| Short Break | `SHORT BREAK` | 05:00 (300s) | `#1ba28b` | Follows Focus rounds 1–3; completing it increments the round |
| Long Break | `LONG BREAK` | 15:00 (900s) | `#698afc` | Follows Focus round 4; completing it restarts at Focus round 1 |

All three screens in Stitch use the same layout; only the accent tokens, the eyebrow, the timer value, the active tab, the active card, and the filled pips change.

## 7. Interaction model

- **START / PAUSE** (`Toggle`): starts or pauses the countdown. The primary button label reads `START` while paused and `PAUSE` while running. While running the timer ticks once per second; pausing preserves the remaining time.
- **RESET** (`Reset`): restores the current phase's full duration and pauses. It does not change phase or round.
- **SKIP PHASE** (`Skip`): immediately advances through the Pomodoro cycle (Focus → Short Break → Focus → … → Long Break after round 4 → Focus round 1), landing paused at the next phase's full duration.
- **Phase tabs** (`Select(Phase)`): jump to Focus, Short Break, or Long Break, paused at full duration. Picking Long Break shows round 4; leaving Long Break for Focus starts a new cycle at round 1; picking Short Break from Focus keeps the current round.
- **Auto-transition**: when the countdown reaches 00:00 the next phase is loaded paused at full duration with the round advanced per the cycle above.
- **Stale ticks**: each start increments a run token; ticks carry that token and are ignored unless the timer is still running under the same token, preventing double-speed ticks after pause/reset/skip/transition.
- **Duration fields** (`DurationInput(Phase, text)`, `CommitDuration(Phase)`): edit a phase's `MM:SS` draft, commit on Enter or blur with strict parsing and clamping (`00:10` minimum; `120:00` Focus maximum; `60:00` break maximum), and revert invalid text to the previous valid time. Active paused phases update `seconds_left` immediately; running phases keep their remaining time. Switching views commits live drafts.
- **Duration steppers** (`Adjust(Phase, ±1)`): change one phase's duration by ±60 seconds within its bounds; update `seconds_left` immediately only when that phase is active and paused (see Bottom status strip). `ResetDurations` restores 25:00 / 05:00 / 15:00 (same paused-active rule) and clears drafts.
- **Completion alert**: reaching `00:00` via a live tick (not `SKIP`) auto-transitions as above and sets the panel flash to the next phase's accent, schedules `ClearFlash(token)` ~1.2s later, plays a subtle native sound and posts a local notification through the isolated effects layer. Sound/notification failures are ignored. Only Focus completions are appended to the session log and saved; break completions still alert but are not logged.
- **View switching** (`SetView`, `ToggleView`): `TIMER` | `STATS` segmented control switches the main view. `H` (lowercase or Shift+uppercase) and `Tab` toggle the two views. Phase tabs only exist in the Timer view; round tracker stays in the header. Switching to Stats refreshes the local "today" boundary.
- **Clear log** (`ClearLog`): first click arms `clear_armed` (button shows `CONFIRM CLEAR?`), second click empties the session list and persists the empty log. Any other interaction or view change disarms it.
- **Keyboard**: `Space` toggles start/pause; `R` resets; `S` skips; `H` or `Tab` toggles Timer/Stats. Bindings match modifiers exactly, so `Shift+R`, `Shift+S`, and `Shift+H` are bound separately alongside unmodified lowercase keys.
- **Hover/pressed feedback**: color-only (surface step changes and ink change); no size, radius, or shadow animation.

## 7b. Persistence and effects boundary

- `state.blood` stays purely deterministic: no clock, filesystem, process, or UI imports. `update(move State, Msg) -> State` handles timer, duration, view, clear-confirm, flash, and session-log transitions; pure helpers compute `Session` recording, today totals, duration/clock formatting, day tags, and streak.
- `effects.blood` declares the `Effects` service (`now`, `load_log`, `save_log`, `alert`) with:
  - `Effects.Live`: local date/time from `std.sys.Clock` + `std.time.local`, JSON log (`{"version":1,"sessions":[…]}`) at `$HOME/Library/Application Support/pomo-app/sessions.json` (dir created on save, malformed/missing file treated as empty), and background `/bin/sh` commands for `afplay /System/Library/Sounds/Tink.aiff` (fallback `osascript -e 'beep'`) plus an `osascript` notification; every failure is swallowed.
  - `Effects.Quiet`: deterministic no-op/test layer (`now -> (0, 0)`).
- `main.blood` provides `std.sys.Host`, `Effects.Live`, and `ui.WindowHost`, loads the log and today's day before opening the window, and runs the event loop. `view.on` is the only glue that calls `Effects` when a tick completes a phase, when Stats opens, when a Focus session is recorded, or when the log is cleared; it schedules ticks and `ClearFlash` through `ui.Cmds`.

## 8. Native window notes and deviations from Stitch

- **Window chrome**: `main.blood` opens a standard `SurfaceMode.Standard` macOS window (960×640) with a transparent full-size content view and hidden title, so the app paints edge-to-edge, uploads the embedded pomegranate logo as the header brand image, and runs the event loop through `Window.run_with`. The native traffic-light buttons overlay the top-left corner; the header reserves a 28pt top strip for them. A truly borderless window is not available through `ui`; `SurfaceMode.FloatingPanel`/`OverlayHud` exist in `ui.app.Runner` but are non-key panels without normal window dragging, so they are intentionally not used. The reserved strip is the only layout deviation from the Stitch canvas.
- **Logo and macOS bundle**: the attached pomegranate artwork is the app's brand mark. `assets/pomo-logo.png` is the source; `assets/AppIcon-1024.png` is the square transparent master used to generate `AppIcon.icns`. `scripts/package-macos.sh` builds the release binary (`blood build --release`), assembles `dist/Pomo.app` (bundle id `com.lordmodh.pomo`, version `0.1.0`, minimum macOS 15.0, executable `pomo`), ad-hoc signs it, and wraps it into `dist/Pomo-macOS-arm64.dmg` and `dist/Pomo-macOS-arm64.zip`.
- **Fonts**: native system faces stand in for JetBrains Mono, Space Grotesk, and Inter (see §3). Sizes, weights, tracking, casing, and tabular digits match.
- **Hover/pressed states**: Stitch shows hover styling and a focus ring; the native app implements hover and pressed fills/ink from the same tokens and lets `ui` draw its focus indicator. No visible outline is added to idle controls.
- **Resizing**: the default window is the designed 960×640. The layout is responsive in width (panel, strip, stats cards, and log stay capped at 896pt and centered); the 448×6 progress bar keeps its designed width and is centered within the panel.
- **Stitch Stats header**: the generated Stats screen kept the phase tabs in the header; the native app hides phase tabs on Stats so they remain part of the Timer view only (per interaction requirement), while the round tracker stays in the header. The `TIMER | STATS` band matches the Stats screen and is shown on both views.
- **Session list length**: the Stats log shows the five most recent completed sessions to fit the fixed 960×640 window without scrolling; the full history remains in the state and JSON file and drives all-time day/streak calculations.

## 9. Implementation map

| File | Responsibility |
|---|---|
| `state.blood` | Pure state machine and session-log logic: `Phase`, `View`, `Session`, `Msg`, `State`, durations/bounds, `update`, `record_focus`, today totals, streak, formatting — no UI, clock, filesystem, or process imports |
| `effects.blood` | Isolated side-effect service (`Effects.Live` JSON persistence + sound/notification; `Effects.Quiet` test layer) |
| `view.blood` | Design tokens, layout, components, shortcuts, tick scheduling, flash timer, and effects glue (`draw`, `on`) |
| `logo_data.blood` | Embedded 64×64 RGBA raster of `assets/pomo-logo.png` (zlib + hex) decoded by `logo_rgba` for the header brand image |
| `main.blood` | Provides host services + `Effects.Live`, loads the log, uploads the logo, and runs the native 960×640 window via `ui.Window.open` + `Window.run_with` |
| `state_tests.blood` | Deterministic state-machine, stepper/clamp, log/totals/streak, view, and alert tests |
| `app_tests.blood` | Headless `ui` tests: logo raster, draw at 960×640, geometry, clicks, steppers, view switch, Stats/clear-log, keyboard, redraws, alert scheduling |
| `effects_tests.blood` | Session-log JSON envelope round-trip and corrupt-file recovery tests |
| `assets/pomo-logo.png`, `assets/AppIcon-1024.png` | Source pomegranate logo and square 1024px transparent app-icon master |
| `scripts/package-macos.sh` | Builds release binary, assembles/signs `dist/Pomo.app` with `Info.plist` + `AppIcon.icns`, creates `.dmg` and `.zip` |
| `DESIGN.md` | This specification |
