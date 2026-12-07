# LifeOS MVP Technical Design

## 1. Architecture

Use feature-first modular architecture.

Layers:
- Presentation
- Domain
- Data

Dependencies must point inward.
Domain must not depend on Flutter or Drift.

Status and priority values:
- `core/database/tables.dart` keeps the string constants used by
  Drift column defaults (`TaskStatus`, `TaskPriority`). They are a
  storage detail and are only imported by the data layer.
- Each feature defines its own domain enums
  (e.g. `features/tasks/domain/entities/`). The data layer maps between
  the stored strings and the domain enums. Stored strings never change.

## 2. State Management

Use Riverpod.

Each feature exposes providers for:
- Data streams
- Current state
- User actions
- Loading and error states

Use reactive database streams where appropriate.

Conventions:
- Lists and single records are exposed as `StreamProvider` /
  `StreamProvider.family` (or `FutureProvider.family` for one-shot reads).
- User actions (create, update, change status, archive, restore) are
  exposed through an `AsyncNotifier` per screen or per feature.
- Repository, data source and use case providers are plain `Provider`s so
  tests can override them. The database comes from `appDatabaseProvider`.
- The current time is injected through a provider returning
  `DateTime Function()` (UTC-capable). No new package is added for this.

## 3. Navigation

Use GoRouter.

Bottom navigation (unchanged, exactly four tabs):
- Today
- Schedule
- Habits
- Review

No fifth tab is added.

Tasks routes (full-screen routes outside the tab shell, so the bottom bar
is hidden while the user is on them):
- `/tasks`: task list screen.
- `/tasks/new`: create task form.
- `/tasks/:id/edit`: edit task form.

`/tasks/new` and `/tasks/:id/edit` are declared as child routes of
`/tasks`. The path strings are added to `AppRoutes`.

The Today screen has a "View All Tasks" action that opens `/tasks` with
`context.push`, so the system back button returns to Today.

Task creation and editing use the dedicated routes above, not modal
sheets. If `:id` does not match a task, the edit screen shows a
"task not found" state (from `NotFoundFailure`) instead of crashing.

## 4. Database

Use Drift with SQLite.

Tables:
- Tasks
- ScheduleEntries
- Habits
- HabitScheduleDays
- HabitLogs
- WeeklyReviews

Use UUID primary keys.

Create indexes for frequently queried columns.

Add unique constraints:
- HabitScheduleDays(habitId, weekday)
- HabitLogs(habitId, localDate)
- WeeklyReviews(weekStartLocal)

Use explicit foreign key relationships.

### 4.1 Tasks table (schema version 2)

| Column | Type | Null | Default |
|---|---|---|---|
| id | TEXT (UUID v4), primary key | no | none |
| title | TEXT, length 1-200 | no | none |
| description | TEXT | yes | none |
| priority | TEXT: low, medium, high | no | medium |
| area | TEXT, canonical lowercase | yes | none |
| status | TEXT: todo, inProgress, done, archived | no | todo |
| dueDateUtcMs | INTEGER | yes | none |
| createdAtUtcMs | INTEGER | no | none |
| updatedAtUtcMs | INTEGER | no | none |
| completedAtUtcMs | INTEGER (new in v2, declared last) | yes | none |

Indexes: `idx_tasks_due_date` (dueDateUtcMs), `idx_tasks_status` (status).
No new index is added in v2.

There is no `CHECK` constraint on `status` or `priority`. Validity is
enforced in the domain layer (see 6.2). Adding a `CHECK` would need a
table rebuild in SQLite and is out of scope.

### 4.2 Schema versioning and migrations

- Schema version 1: the original six tables.
- Schema version 2: adds nullable `tasks.completedAtUtcMs`.

Migration v1 to v2 (`onUpgrade`, step `if (from < 2)`):
- `m.addColumn(tasks, tasks.completedAtUtcMs)` only.
- No data is rewritten, deleted or backfilled.
- Existing `done` tasks keep `completedAtUtcMs = null`. No completion time
  is invented for them.
- `onCreate` (`createAll`) creates the v2 schema for new installs.
- `beforeOpen` keeps `PRAGMA foreign_keys = ON`.

Migration tests are described in section 10.

Drift schema snapshot files are not used (`drift_dev schema dump` does not
work with the pinned package versions, and dependencies are not changed).
The approved migration testing strategy is a hand-built SQL fixture:
`test/fixtures/database/v1_schema.sql` is the exact version 1 schema. The
column `completedAtUtcMs` is declared last in `tables.dart` because
`ALTER TABLE ADD COLUMN` appends it, so an upgraded database and a fresh v2
database have the same column order.

Note: the title length limit (1-200) is a Dart-side Drift check, not an SQL
`CHECK` constraint. Domain validation (section 6.2) is the real enforcement.

## 5. Date and Time

Use UTC timestamps for absolute instants.
Use local_date strings for habit logs.

Use ISO weekday convention:
Monday = 1, Sunday = 7.

Weekly recurring schedules use local weekday
and minute-of-day fields.

### 5.1 Task due dates (local-time semantics)

A task due date is a local calendar day chosen by the user. It is stored
in `dueDateUtcMs` as the UTC millisecond value of that day's local
midnight (`DateTime(y, m, d).toUtc().millisecondsSinceEpoch`). The form
picks a date only, with no time of day.

Queries use half-open local-day ranges, never fixed 24 hour offsets:
- `startOfDay(d) = DateTime(d.year, d.month, d.day)` in local time.
- `startOfNextDay(d) = DateTime(d.year, d.month, d.day + 1)` in local
  time. Building it from calendar fields keeps days correct across
  daylight-saving changes (23 or 25 hour days).
- A task is "due on d" when
  `startOfDay(d).toUtc() <= dueDateUtcMs < startOfNextDay(d).toUtc()`.
- A task is "overdue" when `dueDateUtcMs < startOfDay(today).toUtc()` and
  its status is `todo` or `inProgress`.
- Tasks with no due date never match a "due on" or "overdue" query.

Range matching (not equality) means any stored instant inside the local
day matches, so rows with a non-midnight value still behave correctly.

The range calculation lives in one domain helper. Repositories receive
the already computed UTC bounds, so the data layer has no timezone logic.
Display converts back with `DateTime.fromMillisecondsSinceEpoch(ms)` and
formats the local date.

### 5.2 Task timestamps

- `createdAtUtcMs` is set once at creation.
- `updatedAtUtcMs` is set to the injected clock's current time on every
  write to a task, including status changes, archive and restore.
- `completedAtUtcMs` follows section 6.3.

## 6. Task Module

### 6.1 Domain entity

`Task` is an immutable entity with: id, title, description, priority
(enum), area, status (enum), dueDate (local date, nullable),
completedAt (nullable), createdAt, updatedAt. It has no Flutter or Drift
imports. Conversion to and from `dueDateUtcMs` happens in the data
layer mapper using the rules in 5.1.

### 6.2 Normalization and validation

Validation happens in the domain (use cases or entity factory) before
anything reaches the database. Failures are `ValidationFailure`.

Title:
- Trim leading and trailing whitespace.
- Reject if empty after trimming.
- Reject if longer than 200 characters after trimming.
- Internal whitespace is preserved as typed.
- Case is preserved.

Description:
- Trim. An empty result is stored as null.

Area:
- Trim leading and trailing whitespace.
- Convert to lowercase using `toLowerCase()` for canonical storage.
- An empty result is stored as null.
- Reject if longer than 50 characters after normalization (assumption, to be confirmed).
- Presentation formats the label for display (first letter uppercase,
  e.g. `learning` is shown as `Learning`). The formatting is a
  presentation helper and is never written back to the database.
- Suggested areas offered by the form: work, learning, coding, content,
  health, personal. Custom values are allowed. There is no Areas table.
- Suggestions shown in the UI are the six defaults plus distinct areas
  already used by existing tasks.

Priority:
- Must be one of low, medium, high. Default is medium.

Status:
- Must be one of todo, inProgress, done, archived. A new task is always
  created with status `todo`.

### 6.3 Status lifecycle and completion timestamp

Allowed transitions (from to):

| From | Allowed targets |
|---|---|
| todo | inProgress, done, archived |
| inProgress | todo, done, archived |
| done | todo, inProgress, archived |
| archived | todo |

Any other transition, including a transition to the current status, is
rejected with `ValidationFailure` and changes nothing.

The transition table is defined once in the domain and is used by both
use cases and the UI (to only offer valid actions).

`completedAtUtcMs` rules, applied in the same write as the status change:

| Transition | completedAtUtcMs |
|---|---|
| any to done | set to now |
| done to todo or inProgress | cleared (null) |
| done to archived | kept as is |
| todo or inProgress to archived | stays null |
| archived to todo (restore) | cleared (null) |

Also:
- Archiving never deletes data. An archived task is still a row.
- `updateStatus` is the only operation that changes `status` or
  `completedAtUtcMs`. `updateTask` edits content fields only (title,
  description, priority, area, due date) and never touches these two.
- Archived tasks cannot be edited. The user restores them first.
  (Assumption, to be confirmed.)
- A `done` task that was migrated from v1 has a null `completedAtUtcMs`.
  Reopening it keeps null, and completing it again sets a new timestamp.
  Weekly statistics (Phase 7) count a task as completed in a week only
  when `completedAtUtcMs` is inside that week and the task is `done`, or
  `archived` with a non-null `completedAtUtcMs`. Migrated tasks with a
  null timestamp are not counted in any week.

### 6.4 Listing and ordering

- `watchTasks()` returns non-archived tasks by default, with an optional
  filter by status (including archived).
- Default order: due date ascending with tasks without a due date last,
  then priority high to low, then `createdAtUtcMs` ascending.
- Dashboard "tasks due today" uses `watchTasksForDate(date)` per 5.1 and
  excludes archived tasks.

## 7. Repository Contracts

TaskRepository (interface in `features/tasks/domain/repositories/`). It only
stores and loads data. All rules (validation, transitions, completion time)
are in the use cases.
- watchTasks({TaskStatus? status}): no status means non-archived
- watchTasksForDate(LocalDayRange day): the use case builds the UTC range
- getTask(id)
- getUsedAreas(): for form suggestions
- createTask(task)
- updateTask(task): content fields and updatedAt only
- updateStatus(TaskStatusUpdate): writes status, completedAt and updatedAt
  only if the stored status still equals the validated `expectedStatus`

Task use cases (`features/tasks/domain/usecases/`): CreateTask, UpdateTask,
ChangeTaskStatus, ArchiveTask, RestoreTask, GetTask, WatchTasks,
WatchTasksForDate, GetAreaSuggestions. Archive and restore are use cases on
top of ChangeTaskStatus, not repository methods. RestoreTask only accepts
archived tasks.

Shared time helpers live in `lib/core/time/`: `Clock` (injectable "now")
and `LocalDayRange` / `localDateOnly` (section 5.1).

ScheduleRepository:
- watchScheduleForDate(date)
- watchWeeklySchedule(weekStart): `weekStart` is the local Monday
- getEntry(id)
- createEntry(entry)
- updateEntry(entry): content fields and updatedAt only
- deactivateEntry(id, updatedAt)

HabitRepository (details in section 12.4):
- watchHabits()
- getHabit(id)
- createHabit(habit)
- updateHabit(habit)
- deactivateHabit(id, updatedAt)
- watchLogs(LocalDateRange)
- saveLog(log)
- deleteLog(habitId, date)

ReviewRepository (details in section 14.3):
- watchReview(weekStart)
- saveReview(review)

Weekly statistics are calculated in the domain from the task and habit
repositories (section 14.2), not by the review repository.

## 8. Dashboard Data

Dashboard combines:
- Today's schedule
- Tasks due today
- Habits scheduled today
- Today's completion summary

Do not duplicate source data in dashboard tables.

The Today screen also offers the "View All Tasks" action (section 3).
Details of the dashboard are in section 13.

## 9. Error Handling

The existing `Failure` hierarchy in `core/failures/failure.dart` is used
as is, with no new failure types and no Result/Either dependency:
- `ValidationFailure`: invalid input, including invalid status
  transitions and edits to archived tasks.
- `DatabaseFailure`: the database rejected an operation or failed
  unexpectedly in a way that is not a validation error.
- `NotFoundFailure`: the requested record does not exist
  (`getTask`, `updateTask`, `updateStatus`, `archiveTask`).
- `DuplicateFailure`: a unique record already exists. Tasks have no unique
  key besides the UUID, so the task module does not normally raise it.

Propagation:
1. Use cases validate and normalize, and throw `ValidationFailure`.
2. The data layer repository is the only place that catches Drift and
   SQLite exceptions. It converts them to `DatabaseFailure` (or
   `NotFoundFailure` when a target row is missing). It rethrows with the
   original stack trace (`Error.throwWithStackTrace`).
3. A `Failure` that already is a `Failure` is rethrown unchanged.
4. Any other error type (for example a programming error) is not caught
   and not converted. It must not be silently swallowed.
5. Repository stream methods surface failures as stream errors.
6. Providers expose failures through `AsyncValue.error`. `AsyncNotifier`
   actions use `AsyncValue.guard`-style handling that stores a `Failure`
   in state and leaves unexpected errors visible (Riverpod's error
   reporting, not hidden).
7. `AppProviderObserver` (`lib/app/`) reports provider errors that are
   not a `Failure` to `FlutterError.reportError`, so unexpected errors in
   streams and futures are visible and not swallowed.
8. Presentation maps a `Failure` to a user message using
   `failure.message` (for example a snackbar for actions, an error state
   widget with a retry action for lists, inline field errors for
   `ValidationFailure` in forms). Raw exception text is never shown.

`Failure` is a sealed class that does not currently implement
`Exception`. It is thrown as is, which is valid Dart. Making it
`implements Exception` is optional and is left to implementation. If
done, it is a non-breaking edit to `failure.dart`.

Every screen handles loading, error, empty and success states.

## 10. Testing

Test:
- Task status transitions (every allowed and every rejected pair)
- Task completion timestamp behavior
- Task title, description and area normalization
- Local-day range calculation, including a daylight-saving boundary
- Schedule validation
- Recurring event filtering
- Habit duplicate prevention
- Weekly statistics
- Database persistence
- Database migrations

Migration tests (schema 1 to 2):
- Build a database from `test/fixtures/database/v1_schema.sql`, set
  `PRAGMA user_version = 1`, insert task rows in each status (including a
  `done` row), then open it with the current `AppDatabase` so `onUpgrade`
  runs.
- Verify that all rows and all existing column values are unchanged.
- Verify that the new column exists and is null for existing rows,
  including migrated `done` rows.
- Verify that a task can be written and read with a non-null
  `completedAtUtcMs` after the upgrade.
- Verify that existing unique constraints still reject duplicates.
- Verify that the upgraded schema behaves like a fresh v2 install: compare
  `PRAGMA table_info`, `foreign_key_list`, `index_list` and the index
  definitions in `sqlite_master` for every table.
- Verify `PRAGMA foreign_keys` is on after upgrade.
- Update the existing `schemaVersion` assertion from 1 to 2.

Repository tests use `NativeDatabase.memory()`. Widget tests override the
repository or database providers.

## 11. Schedule Module (Phase 4)

Decisions marked "assumption" are to be confirmed. None of them needs a
schema change: schema stays at version 2 and `ScheduleEntries` is used as
declared in `core/database/tables.dart`.

### 11.1 Domain entity

`ScheduleEntry` is an immutable entity with: id, title, description
(nullable), kind, weekday (ISO 1-7, recurring only), date (local calendar
date, one-time only), startMinuteOfDay, endMinuteOfDay, isActive,
createdAt, updatedAt. It has no Flutter or Drift imports.

`kind` is a domain enum (`recurring`, `oneTime`). The data layer maps it to
the `isRecurring` column.

### 11.2 Normalization and validation

Failures are `ValidationFailure`, thrown by use cases before the database
is touched.

- Title: trim, reject if empty or longer than 200 characters.
- Description: trim, empty becomes null.
- Recurring entry: `weekday` is required (1-7) and `date` must be null.
- One-time entry: `date` is required and `weekday` must be null.
- Start and end: both are minutes of day in 0-1439.
- End must be later than start (requirement 3.5). Equal times are rejected.
- Assumption: an event cannot cross midnight. A late event is entered as
  ending at 23:59 at the latest, or split in two entries.
- Assumption: a recurring entry has no start or end date. It applies every
  week until it is deactivated.
- Assumption: overlapping events are allowed. The app does not block them.
- Stored one-time dates use the `yyyy-MM-dd` format of the local day,
  produced by one helper in `lib/core/time/`. Display formatting is a
  presentation concern.

### 11.3 Queries and ordering

- `watchScheduleForDate(date)`: active recurring entries whose weekday
  equals `date.weekday`, plus active one-time entries whose date equals
  `date`.
- `watchWeeklySchedule(weekStart)`: active recurring entries plus the active
  one-time entries dated from `weekStart` (a local Monday) to the following
  Sunday. Grouping by day is done with `entriesForDay`.
- Inactive entries never appear in either query. Deactivating is the only
  removal operation and never deletes a row.
- Order: `startMinuteOfDay` ascending, then `endMinuteOfDay`, then
  `title` (case-insensitive), then `id`. This makes the order stable.
- Weekday is derived from the local calendar date with `DateTime.weekday`,
  which already uses Monday = 1 and Sunday = 7.

### 11.4 Use cases and routes

Use cases (`features/schedule/domain/usecases/`): CreateScheduleEntry,
UpdateScheduleEntry, DeactivateScheduleEntry, WatchScheduleForDate,
WatchWeeklySchedule. Rules live in the use cases, as for tasks. The
repository only stores and loads data.

- Editing an inactive entry is rejected with `ValidationFailure`.
  Reactivation is not part of the MVP (assumption).
- Updating or deactivating an unknown id throws `NotFoundFailure`.
- `updatedAtUtcMs` is set from the injected clock on every write.

Routes: the Schedule tab shows the weekly screen. The form uses full-screen
routes outside the tab shell: `/schedule/new` and `/schedule/:id/edit`
(constants in `AppRoutes`). The tab count stays at four.

### 11.5 Tests

Validation (every rule above, including equal and reversed times and
the weekday/date exclusion), recurring filtering for each weekday, one-time
filtering, inactive exclusion, ordering ties, repository tests with an
in-memory database, and widget tests for loading, error, empty and success
states.

## 12. Habit Module (Phase 5)

Same conventions as section 11. No schema change: `Habits`,
`HabitScheduleDays` and `HabitLogs` are used as declared. Decisions marked
"assumption" are to be confirmed.

### 12.1 Domain

- `Habit`: id, name, description (nullable), weekdays (a set of ISO
  weekdays 1-7), isActive, createdAt, updatedAt.
- `HabitLog`: id, habitId, date (local calendar date), status, loggedAt.
- `HabitLogStatus` (domain enum): `completed`, `skipped`. The data layer maps
  it to the stored strings.
- `HabitInput` (name, description, weekdays) is normalized like task and
  schedule input: name trimmed, 1-200 characters; description trimmed, empty
  becomes null; weekdays must be a non-empty set of values 1-7.
- Habit names are not required to be unique (assumption).

### 12.2 Logging rules (use cases)

- `SetHabitLog(habitId, date, status)` upserts the log for that habit and
  local date. The `(habitId, localDate)` pair is unique, so a second call
  for the same day changes the existing log and never adds another one
  (requirement 4.4). Rejected with `ValidationFailure` when:
  - the habit is inactive (removed);
  - the date is after today (assumption: no logging in the future);
  - the habit is not scheduled on the weekday of that date (assumption);
  - the date is before the local date the habit was created (assumption:
    tracking starts on the creation day, so a new habit is not shown as
    missed for earlier days).
- `ClearHabitLog(habitId, date)` deletes that log (the user undoing a
  mistake). It does nothing when no log exists. Inactive habits are rejected.
- Unknown habit ids throw `NotFoundFailure`.
- `updateHabit` replaces the scheduled weekdays. Existing logs are never
  rewritten or deleted, even for days that are no longer scheduled.
- Deactivating keeps the habit, its weekdays and its logs. Inactive habits
  are not listed. Editing an inactive habit is rejected. Reactivation is not
  part of the MVP.

### 12.3 Weekly completion

For a habit and a week (Monday to Sunday), the counted days are the days
from the later of the week start and the habit's creation date, up to and
including today, on which the habit is scheduled. For those days:

- `scheduled` is the number of counted days.
- `completed` and `skipped` are the numbers of counted days whose log has
  that status. Logs on days that are not counted are ignored.
- The ratio is `completed / scheduled`, and is absent ("no data") when
  `scheduled` is 0. A skipped day counts as scheduled and not completed.
- Streaks are not part of the MVP.

The calculation is one pure domain function, so the dashboard (Phase 6) and
the weekly review (Phase 7) reuse it.

### 12.4 Repository

`HabitRepository` (domain) only stores and loads data:
- `watchHabits()`: active habits with their weekdays, ordered by name
  (case-insensitive), then id.
- `getHabit(id)`: active or not.
- `createHabit(habit)` and `updateHabit(habit)`: write the habit and its
  weekday rows in one transaction. `updateHabit` writes content fields,
  `updatedAt` and the weekday rows, never `isActive`.
- `deactivateHabit(id, updatedAt)`.
- `watchLogs(LocalDateRange)`: logs with a date inside the inclusive range.
- `saveLog(log)`: inserts, or updates the existing log of the same habit and
  date (keeping its id), in one transaction.
- `deleteLog(habitId, date)`.

`LocalDateRange` (first and last local date, inclusive) lives in
`lib/core/time/` because the weekly review uses it too.
The habit data layer generates ids for weekday rows (UUID v4) through an
injected generator.

### 12.5 Screens and routes

- Habits tab (`/habits`): active habits with their weekdays, this week's
  completion text, and for a habit scheduled today a checkbox (completes, or
  clears when already completed) and a menu (skip, clear, edit, remove).
  Empty, loading and error states. "New habit" button.
- `/habits/new`, `/habits/:id` (detail and history), `/habits/:id/edit`:
  full-screen routes outside the tab shell. The path `/habits/new` is
  declared before `/habits/:id`.
- Detail: week navigation like the schedule screen, the week's completion
  text, and the habit's scheduled days of that week with their status. A day
  that can be logged offers completed, skipped and clear. Future days and
  days before creation are shown without actions (requirement 4.5).
- Form: name, description and weekday chips. All seven weekdays are selected
  by default. Saving with none selected shows an inline error.

### 12.6 Tests

Input validation, completion calculation (creation day floor, future days,
skipped, no scheduled days, ignored logs), each logging rule, upsert without
duplicates, clear, weekday replacement keeping logs, deactivate, ordering,
foreign-key behavior, repository tests with an in-memory database, and
widget tests for loading, error, empty and success states of the list,
detail and form.

## 13. Today Dashboard (Phase 6)

No schema change and no new repository. The dashboard reads the task,
schedule and habit data through those features' own providers.

### 13.1 Layout and ownership

The Today screen (`features/dashboard`) shows, in order: the full date and
weekday (requirement 1.1), the progress card, then three sections. Each
section is owned by its feature, as `TodayTasksSection` already was:

- Today's schedule (`features/schedule`): active events of the day in
  start time order. A "View Schedule" button opens the Schedule tab.
- Today's tasks (`features/tasks`): non-archived tasks due today, with the
  "View All Tasks" button (requirements 1.3 and 1.7).
- Today's habits (`features/habits`): active habits scheduled today that can
  be logged, with the same check-in as the Habits list (checkbox and menu).
  A "View Habits" button opens the Habits tab.

Each section handles its own loading, error (with retry), empty and success
states, so a failure in one section does not hide the others. The empty
texts are "No events today.", "No tasks due today." and "No habits scheduled
today." (requirement 1.6).

Overdue tasks are not listed on Today. They stay on the Tasks screen
(assumption, requirement 1.3 asks for tasks due today).

### 13.2 Progress

`calculateTodayProgress` (dashboard domain) is a pure function:

- Every non-archived task due today counts. It is completed when done.
- Every habit that can be logged today counts. It is completed when
  today's log is completed.
- A habit skipped today is left out of both numbers, so a conscious skip is
  not shown as unfinished (assumption, in line with "sustainable habits
  over productivity pressure").
- Schedule events are not part of progress: they have no done state.
- `ratio` is absent when the total is 0. The card then says "Nothing planned
  for today." Otherwise it shows "X of Y done today" and a progress bar.

The progress provider combines the streams the sections already watch
(tasks due today, active habits, this week's habit logs), so there is no
extra query and no duplicated data. It is loading until all three have a
value and an error as soon as one fails. On error the card says progress
is unavailable and the failing section shows the message with a retry.

### 13.3 Tests

Progress calculation (tasks, habits, skipped, archived, inactive, created
today, other days and habits, no ratio), and widget tests for the empty
state, all sections together with ordering, progress updating after
completing a task or a habit, skipping a habit, loading, error with retry
for a section and for habits, the generic message for unexpected errors,
the tab buttons and opening an event.

## 14. Weekly Review (Phase 7)

No schema change: `WeeklyReviews` is used as declared (one row per week,
unique `weekStartLocal`). Decisions marked "assumption" are to be confirmed.

### 14.1 Screen

The Review tab shows one week at a time (Monday to Sunday) with the same
week navigation as the Schedule screen. The current week is shown first.
Past and future weeks can be opened (assumption: future weeks show no
data, and their notes can be written in advance). Three cards:

- Tasks completed: the count and the list, with completion date.
- Habits: the total completion of all habits and one line per habit.
- Notes: a text field with an explicit "Save notes" button.

Loading, error (with retry) and empty states are handled for the
statistics and for the notes separately, so one failure does not hide the
other.

### 14.2 Statistics

`calculateWeeklyStatistics` (review domain) is a pure function.

Tasks (requirement 5.1):
- A task counts in a week when its `completedAt` is inside the week, in
  local time, as a half-open range from Monday 00:00 (inclusive) to the next
  Monday 00:00 (exclusive), and it is `done`, or `archived` with a
  completion time (design.md section 6.3).
- Tasks with no completion time (completed before schema version 2) are
  never counted in any week.
- Reopening a task clears its completion time, so it leaves the week it was
  counted in.
- The range comes from `LocalDayRange.week`, built from calendar fields, so
  weeks with a daylight-saving change are correct.
- The task repository gets `watchTasksCompletedIn(LocalDayRange)`, ordered by
  completion time, then id. Archived tasks are included only if they have a
  completion time.

Habits (requirement 5.2):
- Uses `calculateHabitCompletion` (section 12.3) for each active habit. A past
  week counts every scheduled day from the habit's start date. The current
  week counts days up to today. A future week counts nothing.
- Habits with nothing counted in the week are not listed.
- Removed (inactive) habits are not included, even for past weeks where they
  have logs (assumption: the review shows the habits the user still keeps).
- Totals add up scheduled, completed and skipped over the listed habits.

### 14.3 Notes and repository

- `SaveWeeklyNotes(weekStart, notes)` moves `weekStart` to its Monday,
  trims the notes and stores empty notes as null (requirements 5.3, 5.4).
- `ReviewRepository.saveReview` inserts, or updates the notes and
  `updatedAt` of the existing review of that week, keeping its id and
  `createdAt`, in one transaction. There is never a second review for the
  same week.
- Clearing notes keeps the review row with null notes. Data is never
  deleted.
- The notes field is filled once when a week is shown. Later changes to the
  stream (for example after saving) do not overwrite what the user is
  typing.

### 14.4 Tests

Statistics (counted and uncounted tasks, null completion time, ordering,
past, current and future weeks, inactive habits, totals), week boundaries
in the repository (start included, end excluded, a week with a clock
change, archived tasks, reopened tasks), notes (trim, empty to null, same
week updates, separate weeks), repository tests with an in-memory database
and widget tests for the screen, week navigation, saving and loading
notes, and the loading, error and generic error states.
