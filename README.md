# LifeOS

LifeOS is a personal life management app for one user. It is local-first and
offline-first: all data stays on the device in SQLite, and the app needs no
account and no internet. Android is the target platform.

## Features

- **Today**: progress, what is on now or next, Quick Capture, open tasks
  from earlier days, today's priorities, schedule, tasks and habits.
- **Tasks**: create, edit, filter and complete tasks with priority, area and
  due date. Opened from the Today screen, not a tab.
- **Schedule**: weekly recurring and one-time entries, each with an optional
  reminder (at the start or 5, 10 or 15 minutes before).
- **Habits**: habits tied to weekdays, with daily logs and weekly completion.
- **Review**: weekly statistics and notes, plus the Daily Wrap-up and the
  Rolling Review of the last few days.
- **Quick Capture / Inbox**: save a thought with one field, process it later
  (convert to task, keep as note, delete).
- **Reminders**: local notifications only, with quiet hours, snooze and
  skip. The app works the same without notification permission.
- **Settings**: light/dark theme, review cadence, reminders, and local
  backup export and restore.

Bottom navigation has four tabs: Today, Schedule, Habits, Review.

## Status

MVP phases are done (`.kiro/specs/lifeos-mvp/tasks.md`). The 1.0 polish
plan (`.kiro/specs/lifeos-v1-polish/tasks.md`) is implemented and tested,
except the checks that need a real device: notification delivery, snooze,
reboot, the permission prompt and the system file dialogs for backups.

## Stack

Flutter, Dart, Riverpod, GoRouter, Drift (SQLite), flutter_local_notifications
with timezone and flutter_timezone, file_picker. Rules and standards are in
`.kiro/steering/`.

## Getting started

```sh
flutter pub get
flutter run
```

## Common commands

```sh
flutter analyze
dart format lib test tool
flutter test
# Regenerate Drift code after any table change.
# --force-jit is required: the default AOT mode fails on the sqlite3 build hooks.
dart run build_runner build --force-jit
```

Generated `*.g.dart` files are committed.

## Seeding the personal routine

`tool/seed_routine.dart` writes the weekly routine from
`.kiro/specs/lifeos-v1-polish/requirements.md` (Appendix A) into a LifeOS
database file. Usage and the adb steps are at the top of the script.

```sh
dart run tool/seed_routine.dart <lifeos.sqlite> --dry-run
dart run tool/seed_routine.dart <lifeos.sqlite> --replace-previous-seed
```

`--replace-previous-seed` deactivates (never deletes) the rows of the first
seed version, so the old and new routines do not show side by side.

## Backups

Settings > Data > Export backup saves a copy of the database to a file you
pick. Restore backup checks the file first, keeps the current data as
`lifeos.before-restore.sqlite` in the app folder and then replaces it.
Backups from older app versions are migrated when opened.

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
Core library desugaring is enabled in `android/app/build.gradle.kts`; it is
required by flutter_local_notifications.

## Project structure

```
lib/
  app/        App widget, theme, router, root shell, provider observer
  core/       Database (Drift), failures, time helpers (clock, local day)
  features/   backup, capture, dashboard, habits, reminders, review,
              schedule, settings, tasks; each with data/, domain/,
              presentation/ as needed
  shared/     Feature-independent widgets, spacing and formatting
test/         Mirrors lib/. Release checks: test/release/.
              Migration SQL fixtures: test/fixtures/database/
```

Layering rules (see `.kiro/steering/structure.md`):

- Only data layers import Drift. Domain and presentation do not.
- Repository interfaces live in `domain/`, implementations in `data/`.
- Features do not import another feature's `data/` layer and have no
  circular dependencies; a screen of another feature is opened by route.
- Other screens, such as Tasks, are full-screen routes outside the tab shell.

## Database and migrations

- Current schema version: 3.
- Every schema change bumps `schemaVersion` and adds an `if (from < N)` step
  in `onUpgrade`. Migrations are additive and never invent values.
- Each migration is tested against a hand-built SQL fixture of the old schema
  (`test/fixtures/database/v1_schema.sql`, `v2_schema.sql`). Fixtures are
  never edited after the schema moves on.

## Time

- Instants are stored as UTC milliseconds.
- Calendar days are computed in local time from calendar fields, never by
  adding 24 hours.
- Code that needs "now" uses the injectable clock (`lib/core/time/`).

## Specs

- `.kiro/specs/lifeos-mvp/` (requirements, design, tasks)
- `.kiro/specs/lifeos-v1-polish/` (requirements, design, tasks)
