# LifeOS

LifeOS is a personal life management app for a single user. It is
local-first and offline-first: all data stays on the device in SQLite, and
the app needs no account and no internet.

MVP modules: Today Dashboard, Tasks, Schedule, Habits, Weekly Review.
Android is the target platform.

## Status

See `.kiro/specs/lifeos-mvp/tasks.md` for the checklist.

- Done: foundation, database (schema v2), task module, schedule module, habit module.
- Next: today dashboard, weekly review,
  release preparation.

## Stack

Flutter, Dart, Riverpod, GoRouter, Drift (SQLite). Details and rules are in
`.kiro/steering/tech.md`.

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

flutter build apk
```

Generated `*.g.dart` files are committed.

## Project structure

```
lib/
  app/        App widget, theme, router, root shell, provider observer
  core/       Database (Drift), failures, time helpers (clock, local day)
  features/   One folder per feature: data/, domain/, presentation/
  shared/     Feature-independent widgets (loading, empty, error states)
test/         Mirrors lib/. Migration SQL fixtures: test/fixtures/database/
```

Layering rules (see `.kiro/steering/structure.md`):

- Only data layers import Drift. Domain and presentation do not.
- Repository interfaces live in `domain/`, implementations in `data/`.
- Features do not import another feature's `data/` layer.
- Bottom navigation has exactly four tabs: Today, Schedule, Habits, Review.
  Other screens, such as Tasks, are full-screen routes.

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
