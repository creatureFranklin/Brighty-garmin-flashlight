# Changelog

All notable changes to this project will be documented in this file.  
This project follows [Semantic Versioning](https://semver.org/).

---

## [Unreleased]

### Added

- N/A

### Changed

- N/A

### Fixed

- N/A

---

## [1.1.2] - 2026-12-02

### Fixed

- fix crashes on AMOLED devices with burn-in protection (e.g. vivoactive 5): the backlight is no longer held on with repeated calls there

---

## [1.1.1] - 2026-06-19

### Added

- add support for Garmin Edge devices (Edge 530/540/550/830/840/850, Edge 1030/1040/1050, Edge Explore 2, Edge MTB)
- add support for additional watches (D2 Mach 2 / Mach 2 Pro, Fenix 8 Pro 47mm, Forerunner 70 / 170 / 170M, Instinct Crossover AMOLED, Venu 4 41mm / 45mm)
- add a unit test suite (color logic, settings, utils) and extract a shared ColorLogic module for testability

### Changed

- settings changes from Garmin Connect now apply without relaunching the app
- detect touch vs button-only devices to position on-screen hints appropriately
- read physical button availability defensively so touch-first devices fall back to touch hints
- guard vibration and backlight APIs so devices without them (e.g. Edge) no longer attempt unsupported calls
- on-screen back / menu buttons now dismiss the donation QR view on touch devices

### Fixed

- fix a crash on launch affecting some touch devices (vivoactive 5, Venu 3, Descent G2)
- prevent hint rendering edge cases from crashing the flashlight view

---

## [1.1.0] - 2025-11-19

### Added

- add new orange and yellow colors for flashlight
- add backlight on setting
- add flashing lights mode: SOS

### Changed

- removed dependency on communication permission

### Fixed

- Improved application stability

---

## [1.0.0] - 2025-10-30

### Added

- Implemented Connect IQ settings and linked them with in-app settings.
- Added configurable flashlight settings parameters.
- Added multi-language support.
- Added initial translations.

### Changed

- Improved interaction with the backlight for a more consistent and readable flashlight effect.
- Improved overall user experience (UI tweaks and behavior adjustments).
- Cleaned up and refactored existing code and comments.
- Updated and improved the README.

### Fixed

- Improved application stability

---

## [0.1.0] - 2025-09-23

### Added

- Project initialization
- Core flashlight view
- README and TODO section
- Donation link (Buy Me a Coffee)

---

## [0.0.1] - 2025-09-15

### Added

- Prototype with screen color toggle
- Early testing on Fenix and Instinct models
