# Technical Standards

## Stack
- Flutter
- Dart
- Riverpod
- GoRouter
- Drift
- SQLite

## Architecture
Feature-first modular architecture.
Separate presentation, domain, and data layers.

## Rules
- UI must not access database directly.
- Business logic must not depend on Flutter widgets.
- Repository interfaces belong to domain.
- Repository implementations belong to data.
- Use immutable domain models where practical.
- Use UUID identifiers.
- Use database migrations.
- Handle loading, error, empty, and success states.

## Database and Migrations
- Current schema version: 2.
- Every schema change bumps `schemaVersion` and adds an explicit
  `if (from < N)` step in `onUpgrade`.
- Migrations are additive. They never drop, rewrite or backfill
  user data, and never invent values for new columns.
- New nullable columns are preferred for existing tables.
- Drift schema snapshot files (`drift_schemas/*.json`) are not used.
  Migrations are tested with a hand-built SQL fixture per old version, for
  example `test/fixtures/database/v1_schema.sql`. A fixture is never edited
  after the schema moves on.
- Every migration has a test that builds an older-version database from its
  SQL fixture (with `PRAGMA user_version` set to that version), inserts
  data, opens it with the current `AppDatabase`, and checks that the data
  is preserved and that the schema matches a fresh install.
- `PRAGMA foreign_keys = ON` is set in `beforeOpen`.
- Regenerate Drift code with `dart run build_runner build --force-jit`
  after any table change (AOT mode fails on the sqlite3 build hooks).
  Generated files are committed.

## Time
- Absolute instants are stored as UTC milliseconds.
- Calendar days are calculated in local time from calendar fields
  (never by adding 24 hours) and converted to UTC for queries.
- Code that needs "now" takes an injectable clock function so tests
  can control time. No new dependency is added for this.

## Error Handling
- Use the `Failure` hierarchy in `core/failures/failure.dart`:
  `ValidationFailure`, `DatabaseFailure`, `NotFoundFailure`,
  `DuplicateFailure`. No Result/Either package.
- Domain and data layers throw typed failures. Only repository
  implementations catch Drift and SQLite exceptions and convert them.
  They preserve the original stack trace.
- Do not catch and ignore unknown errors. Only convert errors that are
  understood.
- Providers expose failures through `AsyncValue`. The presentation
  layer shows `failure.message`, never raw exception text.

## Input Normalization
- Text input is trimmed in the domain layer before validation.
- Optional text that is empty after trimming is stored as null.
- Display formatting is a presentation concern and is never written
  back to the database.

## Testing
- Unit test business logic.
- Test repositories.
- Widget test key screens.
- Test database migrations.
- Use `NativeDatabase.memory()` for repository tests and override
  providers in widget tests.

## Code Quality
- Follow Dart and Flutter conventions.
- Use meaningful names.
- Avoid unnecessary abstractions.
- Keep functions small and focused.
- Run formatter and analyzer before completing tasks.
