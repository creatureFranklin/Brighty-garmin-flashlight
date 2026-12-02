---
name: release
description: Release a new Brighty version - bump CHANGELOG.md, run tests, build the store .iq package, commit, tag vX.Y.Z and push, then hand off the manual Connect IQ Store upload. Use when the user says "/release", "vydej verzi", "udělej release", "release", "nová verze do storu" or asks how to publish the app.
---

# Release Brighty

The Connect IQ Store has no upload CLI: this skill prepares and tags everything, the user uploads the `.iq` by hand at the end.

## 0. Tooling

Read paths, don't guess them:
- SDK: `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg` holds the SDK folder; tools are in its `bin\` (`monkeyc.bat`, `monkeydo.bat`, `connectiq.bat`).
- Java and developer key: `%APPDATA%\Code\User\settings.json` → `monkeyC.javaPath` (set `JAVA_HOME` and put its `bin` first on PATH) and `monkeyC.developerKeyPath`.

## 1. Preconditions

- `git fetch`, then `git status -sb`: on `main`, clean, not behind `origin/main`. Otherwise stop and tell the user.
- `[Unreleased]` in `CHANGELOG.md` must contain real entries (not only `N/A`). If empty, ask what goes in.
- Last version: `git tag` (tags are `vX.Y.Z`) and the newest `## [X.Y.Z]` heading.

## 2. Pick the version

SemVer from the Unreleased content: only Fixed → patch, Added/Changed features → minor. Tell the user the version you picked in one line; if they named one, use theirs.

## 3. Tests

Build tests and run them in the simulator (start `connectiq.bat` in the background first):

```sh
monkeyc.bat -f monkey.jungle -d vivoactive5 -o bin/Brighty-test.prg -y <key> --unit-test
MSYS2_ARG_CONV_EXCL='*' monkeydo.bat bin/Brighty-test.prg vivoactive5 /t
```

From Git Bash `/t` must be protected with `MSYS2_ARG_CONV_EXCL` or it becomes a path. Any FAILED/ERROR → stop.

## 4. Changelog

Move the Unreleased entries into a new section right under it, dated today, keep only the non-empty subsections, and reset Unreleased to the `N/A` template:

```markdown
## [Unreleased]

### Added

- N/A

### Changed

- N/A

### Fixed

- N/A

---

## [X.Y.Z] - YYYY-MM-DD

### Fixed

- ...
```

## 5. Build the store package

```sh
monkeyc.bat -e -r -f monkey.jungle -o bin/Brighty.iq -y <key>
```

`-e` exports all products from `manifest.xml`, `-r` is a release build. Must print `BUILD SUCCESSFUL`; `bin/` is gitignored.

## 6. Commit, tag, push

Pushing is outward-facing: unless the user already said to push in this request, show the version and ask once before this step.

```sh
git add CHANGELOG.md
git commit -m "(chore): update changelog for version X.Y.Z"
git tag -a vX.Y.Z -m "vX.Y.Z"
git push origin main vX.Y.Z
```

## 7. Hand off

Tell the user, in their language:
- path to `bin/Brighty.iq`;
- upload it at apps.garmin.com → Developer Dashboard → Brighty → Upload new version, version number `X.Y.Z`, release notes from the new changelog section (paste them in the reply);
- anything not verified (e.g. fix not tested on real hardware).
