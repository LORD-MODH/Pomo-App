# POMO — Native Pomodoro Timer

POMO is a native desktop Pomodoro timer for macOS, written in [Blood](https://bloodlang.dev) with the Blood `ui` toolkit. It pairs a 25/5/15 focus cycle with a strictly square, dark, high-contrast interface: coral Focus, teal Short Break, periwinkle Long Break. Editable `MM:SS` duration fields, per-phase minute steppers, completion alerts, and a local session log with daily stats are built in.

**Latest release:** [https://github.com/LORD-MODH/Pomo-App/releases/latest](https://github.com/LORD-MODH/Pomo-App/releases/latest)

## Features

- **Three-phase Pomodoro cycle** — Focus (default `25:00`), Short Break (`05:00`), and Long Break (`15:00`); a long break follows every fourth focus round.
- **Editable `MM:SS` durations** — Each phase card has a compact, square-cornered monospace field. Edit the time and press **Enter** or click away (**blur**) to apply it.
  - Focus accepts `00:10`–`120:00`; breaks accept `00:10`–`60:00`. Out-of-range valid times clamp to the nearest bound.
  - Invalid input reverts to the previous valid `MM:SS`.
  - Editing the active paused phase updates the countdown immediately. Edits made while the phase is running apply on the next **Reset** or phase transition.
- **`- [N MIN] +` steppers** — Step each phase by whole minutes while keeping any second precision already set.
- **`RESET DEFAULTS (25/5/15)`** — Restores `25:00`, `05:00`, and `15:00` and clears live edits.
- **Quiet completion feedback** — At `00:00` the timer advances to the next phase, briefly tints the panel in that phase's accent, plays a sound, and posts a macOS notification. Completed Focus sessions are logged.
- **Stats view** — `TIMER | STATS` switches between the timer and a summary of today's Focus sessions, focused minutes, day streak, and the five most recent sessions. `CLEAR LOG` requires two clicks to confirm.
- **Persistent local log** — Focus sessions are saved as JSON at `~/Library/Application Support/pomo-app/sessions.json`.
- **Native presentation** — A 960×640 custom window with an embedded pomegranate app icon and header mark, monospace timer digits, tabular digits, 0px corner radii throughout, and no drop shadows.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| `Space` | Start / pause the current phase |
| `R` | Reset the current phase to its configured duration and pause |
| `S` | Skip to the next phase |
| `H` or `Tab` | Toggle between the Timer and Stats views |
| `Enter` (while editing a duration) | Apply the `MM:SS` value |

Global timer shortcuts are ignored while a duration field is focused; press `Enter` or move focus away first.

## Download and install (macOS)

The latest release provides two Apple Silicon (`arm64`) artifacts:

- `Pomo-macOS-arm64.dmg` — Open the disk image, then drag **Pomo.app** into **Applications**.
- `Pomo-macOS-arm64.zip` — Unzip and move **Pomo.app** into **Applications**.

**Requirements:** macOS 15 or later on Apple Silicon.

### Gatekeeper / unsigned build

The app is **ad-hoc signed** for local distribution and is **not notarized** with an Apple Developer ID. On first launch macOS may say that the app cannot be opened or is from an unidentified developer.

To open it:

1. Right-click (or Control-click) **Pomo.app** in Finder, choose **Open**, then confirm **Open**.
2. If macOS still blocks it, remove the quarantine attribute from Terminal:

   ```bash
   xattr -dr com.apple.quarantine /Applications/Pomo.app
   open /Applications/Pomo.app
   ```

Only download POMO from the official release page linked above.

## Build from source

POMO is built with **Blood v0.0.26**, a pre-alpha toolchain under active development. Expect language, standard-library, and UI APIs to change between Blood versions; use the toolchain version pinned by this repository.

### Prerequisites

- macOS 15+ on Apple Silicon
- Blood installed under `~/.blood/bin` (or otherwise on `PATH`)
- `codesign`, `hdiutil`, `iconutil`, `sips`, and `plutil` (included with Xcode Command Line Tools / macOS)

### Build and run

```bash
export PATH="$HOME/.blood/bin:$PATH"

# Type-check, lint, and run the 39 deterministic tests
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

- `dist/Pomo.app`
- `dist/Pomo-macOS-arm64.dmg`
- `dist/Pomo-macOS-arm64.zip`

## Project layout

| File | Purpose |
| --- | --- |
| `state.blood` | Pure state machine: phases, seconds-based durations, `MM:SS` parsing/clamping, session log, stats helpers |
| `effects.blood` | Isolated side effects (`Effects.Live` for clock/log/sound/notification, `Effects.Quiet` for tests) |
| `view.blood` | Layout, design tokens, timer/stats views, duration fields, steppers, shortcuts, and effect orchestration |
| `main.blood` | Native window entry point, logo texture upload, and `ui.WindowHost` loop |
| `logo_data.blood` | Embedded 64×64 RGBA pomegranate logo raster |
| `state_tests.blood` | Deterministic tests for transitions, parsing, clamping, drafts, and completion |
| `app_tests.blood` | Headless UI tests for layout, controls, fields, Enter/blur behavior, and timer updates |
| `scripts/package-macos.sh` | Release build and macOS `.app` / `.dmg` / `.zip` packaging |
| `DESIGN.md` | Design tokens, geometry, and screen specification |
