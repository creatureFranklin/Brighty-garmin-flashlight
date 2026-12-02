# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Brighty is a Garmin Connect IQ **watch-app** written in Monkey C (min API 3.2.0) that turns the screen into a flashlight, with selectable colors, auto-off timer, backlight control and an SOS flashing mode. Target devices (watches and Edge bike computers) are listed in `manifest.xml`; that file is generated — edit products/attributes via the VS Code Monkey C extension commands ("Monkey C: Edit Products", "Edit Application") rather than by hand.

## Build, run, test

Normal workflow is the VS Code Monkey C extension: `.vscode/launch.json` has "Run App" and "Run Tests" configs (device picked at launch). Command-line equivalents with the Connect IQ SDK `bin/` on PATH (`<device>` is any product id from `manifest.xml`, e.g. `fenix7`; `<key>` is your developer key `.der`):

```sh
monkeyc -f monkey.jungle -d <device> -o bin/Brighty.prg -y <key>              # build
connectiq                                                                      # start simulator
monkeydo bin/Brighty.prg <device>                                              # run in simulator
monkeyc -f monkey.jungle -d <device> -o bin/Brighty-test.prg -y <key> --unit-test
monkeydo bin/Brighty-test.prg <device> /t                                      # all tests
monkeydo bin/Brighty-test.prg <device> /t testMinReturnsFirstWhenSmaller       # single test
```

`monkey.jungle` puts `source;test` on the source path for every build; `(:test)` functions only activate with `--unit-test`. Tests are free functions `(:test) function testX(logger as Test.Logger) as Boolean` in `test/*.mc`. `monkey.jungle` and `.vscode/` are listed in `.gitignore` but are tracked — changes to them still need to be committed deliberately.

## Architecture

- **Entry**: `BrightyApp` creates `FlashlightView` + `BrightyDelegate`. `onSettingsChanged` (phone-side Connect IQ settings changed) calls `SettingsService.refreshCacheFromProperties()` and resyncs the active view's backlight keep-alive.
- **Views**: `FlashlightView` (steady light, cycles colors on keys/taps, opens settings on menu) and `FlashingView` (SOS/strobe, driven by a timer stepping through `ColorLogic.buildPattern`, 1 unit = 250 ms). Both delegate shared logic to `ColorLogic` (extracted so it is unit-testable) and use `AutoOffController` (timer that switches to black after `autoOffSec`) and `BacklightKeepAlive` (periodically re-triggers the backlight).
- **Settings** all live in `source/SettingsMenu.mc`:
  - `SettingsService` (static) is the single read/write path to `Application.Properties`, with defaults and try/catch around every access. Property keys must match `resources/settings/properties.xml` (and phone UI in `settings.xml`).
  - `SettingsService._composeSelectedColors()` builds the actual cycle order: white first (plus extra grey shades `0xbfbfbf`, `0x808080` on full-color devices), then other enabled colors, then black last. On low-color devices every color is mapped through `UtilsColorCompat.to8Color` and deduplicated.
  - `SettingsModel` / `SettingsMenuBuilder` / `*MenuDelegate` implement the on-watch `Menu2` settings UI, keyed by the symbols in `SettingsIds`.
- **Device compatibility helpers**: `UtilsColorCompat.isLowColorDevice()` (probes `createBufferedBitmap` with a 9-color palette), `DeviceButtons` (reads `inputButtons` defensively — absent/null on touch-first devices), `UiUtils.isRound/isTouch` and label-drawing helpers for hints. Always guard newer APIs with `has` checks and try/catch; many supported devices are old or monochrome/8-color.
- **Localization**: `resources/` is English; `resources-cs/` and `resources-de/` mirror the same files (strings, settings, layouts, drawables). Any new string or setting must be added to all three. Use `Utils._t(Rez.Strings.x)` to load strings.

## Conventions

- Record user-visible changes in `CHANGELOG.md` under `[Unreleased]` (Keep a Changelog style, SemVer).
- Commit messages use a `(type): description` prefix, e.g. `(fix): ...`, `(chore): ...`; branches are `feature/…`, `fix/…`, `chore/…`.
