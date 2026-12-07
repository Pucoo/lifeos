# LifeOS MVP Implementation Tasks

## Phase 1: Project Foundation
- [x] Create Flutter project.
- [x] Configure dependencies.
- [x] Configure application theme.
- [x] Configure GoRouter.
- [x] Configure Riverpod.
- [x] Create base folder structure.
- [x] Configure linting and formatting.
- [x] Create initial app shell.

## Phase 2: Database
- [x] Configure Drift.
- [x] Create Tasks table.
- [x] Create ScheduleEntries table.
- [x] Create Habits table.
- [x] Create HabitScheduleDays table.
- [x] Create HabitLogs table.
- [x] Create WeeklyReviews table.
- [x] Configure foreign keys and indexes.
- [x] Add migration strategy.
- [x] Test database CRUD operations.

## Phase 3: Task Module

Specification decisions: design.md sections 3, 4, 5.1, 6, 7, 9, 10.

### 3.0 Schema version 2 (must be done first)
- [x] Create the exact v1 SQL fixture `test/fixtures/database/v1_schema.sql`.
      Review it before changing the schema.
- [x] Add nullable `completedAtUtcMs` integer column to Tasks (declared
      last in the table).
- [x] Bump `schemaVersion` from 1 to 2.
- [x] Add `if (from < 2)` step in `onUpgrade` that only calls
      `m.addColumn(tasks, tasks.completedAtUtcMs)`.
- [x] Regenerate Drift code (`dart run build_runner build --force-jit`;
      the default AOT mode fails because `dart compile` does not support
      the sqlite3 build hooks).
- [x] Update the existing schema test (version 1 to 2).
- [x] Add migration tests (SQL fixture strategy, no schema snapshot files):
      data in all four statuses survives, fields unchanged, new column null,
      non-null completion time can be written and read, foreign keys on,
      unique constraints still work, upgraded schema equals a fresh v2.

### 3.1 Domain
- [x] Create Task entity, TaskStatus enum and TaskPriority enum.
- [x] Define the status transition table and completion timestamp rules.
- [x] Implement title, description and area normalization and validation.
- [x] Implement the local-day range helper (due on, overdue).
- [x] Create TaskRepository contract.
- [x] Create task use cases: create, update, change status, archive,
      restore, get, watch all, watch for date, area suggestions.
- [x] Domain unit tests (transitions, completion time, normalization,
      local-day ranges, ordering, use cases with a fake repository).

### 3.2 Data
- [x] Create task data source (the only Drift access for tasks).
- [x] Create row to entity mapper (status, priority and due date).
- [x] Implement TaskRepository, converting Drift errors to typed
      Failures and keeping stack traces (`core/database/database_errors.dart`).
- [x] Repository tests with an in-memory database.

### 3.3 Presentation
- [x] Add task providers (repository, use cases, list streams, actions).
- [x] Add shared empty, error and loading widgets in `lib/shared/widgets/`.
- [x] Add `/tasks`, `/tasks/new` and `/tasks/:id/edit` routes.
- [x] Add "View All Tasks" action to the Today screen, with today's date
      and today's tasks.
- [x] Build task list screen (filters: Active, To do, In progress, Done,
      Archived).
- [x] Build task form (create and edit) with area suggestions.
- [x] Add task status updates offering only valid transitions.
- [x] Add task archive and restore functionality.
- [x] Report unexpected provider errors (`AppProviderObserver`).

### 3.4 Tests
- [x] Unit tests: transitions, completion timestamps, normalization,
      validation, local-day ranges (including a daylight-saving case).
- [x] Repository tests with an in-memory database.
- [x] Widget tests for the Today section, list screen and form (loading,
      error, empty and success states).
- [x] Update `test/widget_test.dart` for the Today screen change.
- [x] Run flutter analyze, flutter test (123 passing) and
      flutter build apk.

## Phase 4: Schedule Module

Specification decisions: design.md section 11 (assumptions to confirm).

- [x] Create ScheduleEntry entity.
- [x] Implement recurring schedule queries.
- [x] Implement one-time schedule queries.
- [x] Build weekly schedule screen.
- [x] Build schedule form.
- [x] Add time validation.
- [x] Write schedule tests.
- [x] Run flutter analyze and flutter test (197 passing). `flutter build apk`
      was not run for Phase 4.

## Phase 5: Habit Module

Specification decisions: design.md section 12 (assumptions to confirm).

- [x] Create Habit entity.
- [x] Implement habit scheduling.
- [x] Implement habit logs.
- [x] Build habit list screen.
- [x] Build habit form.
- [x] Add completion and skip actions.
- [x] Calculate weekly completion.
- [x] Write habit tests.
- [x] Run flutter analyze and flutter test (301 passing). `flutter build apk`
      was not run for Phase 5.

## Phase 6: Today Dashboard

Specification decisions: design.md section 13 (assumptions to confirm).

- [x] Combine today's schedule.
- [x] Combine today's tasks (via the task domain repository).
- [x] Combine today's habits.
- [x] Build dashboard UI.
- [x] Add completion progress.
- [x] Add empty and error states.
- [x] Write dashboard tests.
- [x] Run flutter analyze and flutter test (322 passing). `flutter build apk`
      was not run for Phase 6.

## Phase 7: Weekly Review

Specification decisions: design.md section 14 (assumptions to confirm).

- [x] Calculate weekly task statistics using `completedAtUtcMs`
      (tasks with a null value are not counted).
- [x] Calculate weekly habit statistics.
- [x] Build weekly review screen.
- [x] Add weekly notes.
- [x] Test weekly date boundaries.
- [x] Run flutter analyze and flutter test (374 passing). `flutter build apk`
      was not run for Phase 7.

## Cleanup between Phase 7 and 8
- [x] Share one `ActionNotifier` base for the task, schedule, habit and
      review action notifiers (was four copies of the same `_run`).
- [x] Share weekday names in `lib/shared/formatting/weekday_names.dart`
      (was defined in four places).
- [x] Run flutter analyze and flutter test (382 passing).

## Phase 8: Release Preparation
- [x] Test offline behavior (`test/release/offline_test.dart`: no INTERNET
      permission, no networking package).
- [x] Test app restart persistence
      (`test/release/restart_persistence_test.dart`).
- [x] Test database migration (`test/core/database/migration_test.dart`,
      v1 to v2, already existed).
- [x] Test Android screen sizes (`test/release/screen_size_test.dart`, empty
      data only; fixed Today header overflow at 2x text).
- [x] Review accessibility (`test/release/accessibility_test.dart`,
      automated guidelines only; no manual TalkBack review).
- [x] Run flutter analyze (no errors; remaining infos are the
      `material.dart` deprecation).
- [x] Run flutter test (451 passing).
- [~] Configure release signing: `build.gradle.kts` reads
      `android/key.properties`; without it the release is unsigned. The
      keystore itself is still to be created by the user.
- [x] Remove `sqlite3_flutter_libs` (no-op since sqlite3 3.x).
- [x] Build Android release (run by the user).
