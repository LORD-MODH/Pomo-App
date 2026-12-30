# POMO — Native Pomodoro Timer

POMO is a native desktop Pomodoro timer for macOS, written in [Blood](https://bloodlang.dev) with the Blood `ui` toolkit. It pairs a 25/5/15 focus cycle with a strictly square, high-contrast interface, four live themes, completion ringtones, an in-app completion alert banner, and a local session log with daily stats.

**Latest release:** [https://github.com/LORD-MODH/Pomo-App/releases/latest](https://github.com/LORD-MODH/Pomo-App/releases/latest)

## Features

- **Three-phase Pomodoro cycle** — Focus (default `25:00`), Short Break (`05:00`), and Long Break (`15:00`); a long break follows every fourth focus round.
- **Editable `MM:SS` durations** — Each phase card has a compact, square-cornered monospace field. Edit the time and press **Enter** or click away (**blur**) to apply it.
  - Focus accepts `00:10`–`120:00`; breaks accept `00:10`–`60:00`. Out-of-range valid times clamp to the nearest bound.
  - Invalid input reverts to the previous valid `MM:SS`.
  - Editing the active paused phase updates the countdown immediately. Edits made while the phase is running apply on the next **Reset** or phase transition.
- **`- [N MIN] +` steppers** — Step each phase by whole minutes while keeping any second precision already set.
- **`RESET DEFAULTS (25/5/15)`** — Restores `25:00`, `05:00`, and `15:00` and clears live edits.
- **Completion alert banner** — At `00:00` a sharp, full-width banner appears directly below the header in the upcoming phase's accent (`FOCUS COMPLETE — SHORT BREAK READY`, `FOCUS COMPLETE — LONG BREAK READY`, or `BREAK OVER — FOCUS READY`). It stays until clicked or the next action; the timer panel also briefly tints in that accent.
- **Notification ringtone picker** — Choose `GLASS`, `PING`, `HERO`, `SUBMARINE`, `BASSO`, or `MUTE` on the Settings screen, with a compact `PREVIEW` button. The selected macOS system sound plays on phase completion through background `afplay`; `MUTE` disables sound. A macOS Notification Center banner is also posted (failures are ignored silently).
- **Auto-start** — Turn `AUTO: OFF` to have phase completion pause at the next phase and wait for `SPACE`/`START` (default), or `AUTO: ON` to begin the next countdown immediately. A compact `AUTO` indicator appears beside the round tracker while enabled.
- **Four live themes** — `BRUTALIST DARK` (default), `TOKYO NIGHT`, `MONOCHROME`, and `LIGHT PAPER`, each with a sharp five-band swatch preview. Switching applies immediately across Timer, Stats, and Settings, persists, and is restored on launch. Every control uses explicit theme-matched button tokens (no fallback to native host colors): Light Paper keeps light paper fills, dark ink, and crisp dark borders on inactive tabs, `RESET`, `SKIP PHASE`, `CLEAR LOG`, and the `-`/`+` steppers, while accent fills stay reserved for active/primary buttons. All button text pairs meet WCAG AA contrast.
- **Stats view** — `TIMER | STATS | SETTINGS` switches between the timer, a summary of today's Focus sessions, focused minutes, day streak, the five most recent sessions, and Settings. `CLEAR LOG` requires two clicks to confirm.
- **Persistent local state** — Focus sessions save to `~/Library/Application Support/pomo-app/sessions.json`; theme, ringtone, and auto-start preferences save to `~/Library/Application Support/pomo-app/settings.json`.
- **Native presentation** — A 960×640 custom window (resizable down to 720×640) with an embedded pomegranate app icon and header mark, monospace timer digits, tabular digits, 0px corner radii throughout, and no drop shadows. The header, banner, and views share a responsive centered column capped at 896pt with balanced outer padding; the header brand, centered phase tabs, and round tracker stay on one baseline without overlap at the minimum width. The phase and view tab bars share the window centerline (phase segments are label-proportioned, view segments are equal-width and fixed across Timer/Stats/Settings), and every tab and button label is cap-trimmed and vertically centered; the phase cards and ringtone grid never overlap or clip at the minimum size.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| `Space` | Start / pause the current phase |
| `R` | Reset the current phase to its configured duration and pause |
| `S` | Skip to the next phase |
| `H` or `Shift+H` | Jump to the Stats view |
| `Tab` | Cycle Timer → Stats → Settings → Timer |
| `Enter` (while editing a duration) | Apply the `MM:SS` value |

Global timer shortcuts are ignored while a duration field is focused; press `Enter` or move focus away first. All Settings controls (theme tiles, ringtone buttons, `PREVIEW`, and `AUTO` toggle) are clickable; view tabs and the completion banner are clickable as well (`TAB` above refers to the Tab key for view cycling).

## Download and install (macOS)

The latest release provides two Apple Silicon (`arm64`) artifacts:

- `Pomo-macOS-arm64.dmg` — Open the disk image, drag **Pomo.app** into **Applications**, then launch it from Applications.
- `Pomo-macOS-arm64.zip` — Unzip and move **Pomo.app** into **Applications**.

A Homebrew Cask definition is included at `Casks/pomo.rb` for the `v0.2.0` DMG.

**Requirements:** macOS 15 or later on Apple Silicon.

### Gatekeeper / unsigned build

The app is **ad-hoc signed** for local distribution and is **not notarized** with an Apple Developer ID. This is why macOS may show:

> “Apple could not verify ‘Pomo.app’ is free of malware that may harm your Mac or compromise your privacy.”

This warning appears for locally built/ad-hoc signed apps that were downloaded from the internet; it does not mean the app contains malware. On macOS 15 and later, right-clicking **Open** may not be offered. Use one of these methods instead:

**Option 1 — System Settings (macOS 15+)**

1. Drag **Pomo.app** into **Applications**, then try to open it once so the warning appears and dismiss it.
2. Open **System Settings → Privacy & Security**.
3. Scroll down to the **Security** section and click **Open Anyway** next to `Pomo.app`.
4. Authenticate and confirm **Open**.

**Option 2 — Terminal (removes the download quarantine flag)**

```bash
xattr -dr com.apple.quarantine /Applications/Pomo.app
open /Applications/Pomo.app
```

To verify the flag was removed:

```bash
xattr -l /Applications/Pomo.app
```

If you see a “damaged” message, make sure the app is in `/Applications` and run the `xattr` command above again. Only download POMO from the official release page linked above.

A completely warning-free download requires signing with an Apple Developer ID certificate and notarizing the app with Apple's notary service; this repository's release artifacts are ad-hoc signed only.

## Build from source

POMO is built with **Blood v0.0.26**, a pre-alpha toolchain under active development. Expect language, standard-library, and UI APIs to change between Blood versions; use the toolchain version pinned by this repository.

### Prerequisites

- macOS 15+ on Apple Silicon
- Blood installed under `~/.blood/bin` (or otherwise on `PATH`)
- `codesign`, `hdiutil`, `iconutil`, `sips`, and `plutil` (included with Xcode Command Line Tools / macOS)

### Build and run

```bash
export PATH="$HOME/.blood/bin:$PATH"

# Type-check, lint, and run the 55 deterministic tests
blood check
blood lint
blood test

# Run the desktop app locally
blood run pomo_app.main

# Build the release binary, Pomo.app, .dmg, and .zip under dist/
./scripts/package-macos.sh

# Verify the ad-hoc signature
codesign --verify --verbose dist/Pomo.app
```

Package dependencies (`ui`, `ui.tokens`, and test dependency `ui.doc`) are resolved from `package.lock` by the Blood package manager.

Packaged outputs:

- `dist/Pomo.app` (version `0.2.0`)
- `dist/Pomo-macOS-arm64.dmg`
- `dist/Pomo-macOS-arm64.zip`

## Project layout

| File | Purpose |
| --- | --- |
| `state.blood` | Pure state machine: phases, seconds-based durations, `MM:SS` parsing/clamping, view/settings state, themes, ringtones, auto-start transitions, completion banner, session log, stats helpers |
| `effects.blood` | Isolated side effects (`Effects.Live` for clock, log/settings persistence, ringtone preview, alert sound/notification; `Effects.Quiet` for tests) |
| `view.blood` | Theme palettes and semantic button tokens, responsive centered layout, timer/stats/settings views, completion banner, duration fields, steppers, shortcuts, and effect orchestration |
| `main.blood` | Native window entry point (default 960×640, minimum 720×640, native theme matched to the persisted palette), persisted log/settings loading, logo texture upload, and `ui.WindowHost` loop |
| `logo_data.blood` | Embedded 64×64 RGBA pomegranate logo raster |
| `state_tests.blood` | Deterministic tests for transitions, parsing, clamping, drafts, settings, auto-start, banner, and completion |
| `app_tests.blood` | Headless UI tests for layout, tab alignment/centering and cap-trimmed button labels across themes, responsive geometry (720/800/960/1440pt), WCAG button-token contrast, themes, Settings controls, view cycling, fields, banner, auto-start scheduling, and timer updates |
| `effects_tests.blood` | Session-log and settings JSON envelope round-trips, live settings persistence, and corrupt-file recovery |
| `scripts/package-macos.sh` | Release build and macOS `.app` / `.dmg` / `.zip` packaging |
| `Casks/pomo.rb` | Homebrew Cask for the `v0.2.0` DMG |
| `DESIGN.md` | Design tokens, theme palettes, semantic button tokens, responsive geometry, and screen specification |
