# LifeOS

LifeOS is a personal life management app for one user. It is local-first and
offline-first: all data stays on the device in SQLite, and the app needs no
account and no internet. Android is the target platform.

## Features

- **Today**: one screen with today's schedule, tasks and habits, plus a
  completion progress summary.
- **Tasks**: create, edit, filter and complete tasks with priority, area and
  due date. Opened from the Today screen, not a tab.
- **Schedule**: weekly recurring and one-time entries.
- **Habits**: habits tied to weekdays, with daily logs and weekly completion.
- **Review**: weekly task and habit statistics and free-form weekly notes.

Bottom navigation has four tabs: Today, Schedule, Habits, Review.

## Status

All eight phases of the MVP checklist (`.kiro/specs/lifeos-mvp/tasks.md`)
are done except release signing.

- The release build is unsigned until you add a keystore (see
  [Release build](#release-build)).
- Offline, restart persistence, screen size and accessibility checks are
  automated tests in `test/release/`. They run on empty data only. There has
  been no manual TalkBack review and no test on a physical device.

## Stack

Flutter, Dart, Riverpod, GoRouter, Drift (SQLite). Rules and standards are in
`.kiro/steering/`.

## Getting started

```sh
flutter pub get
flutter run
```

## Common commands

```sh
flutter analyze
dart format lib test
flutter test
# Regenerate Drift code after any table change.
# --force-jit is required: the default AOT mode fails on the sqlite3 build hooks.
dart run build_runner build --force-jit
```

Generated `*.g.dart` files are committed.

## Release build

Release signing reads `android/key.properties` (git-ignored):

```properties
storeFile=/absolute/path/to/upload-keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Without this file the release APK is unsigned and cannot be installed. The
debug key is never used for release. Then run `flutter build apk --release`.

## Project structure

```
lib/
  app/        App widget, theme, router, root shell, provider observer
  core/       Database (Drift), failures, time helpers (clock, local day)
  features/   dashboard, habits, review, schedule, tasks
              each with data/, domain/, presentation/
  shared/     Feature-independent widgets and formatting
test/         Mirrors lib/. Release checks: test/release/.
              Migration SQL fixtures: test/fixtures/database/
```

Layering rules (see `.kiro/steering/structure.md`):

- Only data layers import Drift. Domain and presentation do not.
- Repository interfaces live in `domain/`, implementations in `data/`.
- Features do not import another feature's `data/` layer.
- Other screens, such as Tasks, are full-screen routes outside the tab shell.

## Database and migrations

- Current schema version: 2.
- Every schema change bumps `schemaVersion` and adds an `if (from < N)` step
  in `onUpgrade`. Migrations are additive and never invent values.
- Each migration is tested against a hand-built SQL fixture of the old schema
  (for example `test/fixtures/database/v1_schema.sql`). Fixtures are never
  edited after the schema moves on.

## Time

- Instants are stored as UTC milliseconds.
- Calendar days are computed in local time from calendar fields, never by
  adding 24 hours.
- Code that needs "now" uses the injectable clock (`lib/core/time/`).

## Specs

- `.kiro/specs/lifeos-mvp/requirements.md`
- `.kiro/specs/lifeos-mvp/design.md`
- `.kiro/specs/lifeos-mvp/tasks.md`
