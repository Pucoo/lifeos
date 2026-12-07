# LifeOS 1.0 Polish Technical Design

Extends `.kiro/specs/lifeos-mvp/design.md`. Architecture, error handling,
time rules and testing rules from the MVP design and the steering files
still apply. This document describes what was built.

## 1. Starting point (verified before the work)

- Schema version 2, six tables, migration v1 to v2 with a SQL fixture.
- `flutter analyze`: no issues. `flutter test`: 456 passing.
- Light theme only. No notification, time zone or file picker package.
- `tool/seed_routine_data.dart` held the old routine (sleep 21:30).

## 2. Feature map and dependencies

| Feature | Owns | Uses (domain or presentation of) |
| --- | --- | --- |
| `capture` | Captures, Inbox, Quick Capture sheet | tasks |
| `review` | Weekly review, Daily Wrap-up, priorities, Rolling Review | tasks, habits, capture, settings |
| `settings` | AppSettings, Settings screen | backup (widget) |
| `reminders` | Reminder planner and scheduler, reminder settings | schedule, settings |
| `backup` | Export and restore | none |
| `dashboard` | Today | tasks, schedule, habits, capture, review |

There are no cycles. To keep it that way, screens of another feature are
opened by route only (`/capture`, `/settings/reminders`), never imported:
the Tasks screen opens Quick Capture through `/capture`, and Settings
links to the reminder settings by route.

## 3. Schema version 3 (one migration)

All 1.0 tables ship in one additive step, `if (from < 3)`:

- `schedule_entries.reminder_offset_minutes` INTEGER NULL. Existing
  entries get NULL (no reminder).
- `captures` (`id`, `content` 1-1000, `status` `inbox`/`note`, created and
  updated UTC ms), index on `status`.
- `daily_notes` (`id`, `local_date` unique, `note` nullable, timestamps).
- `daily_priorities` (`id`, `local_date`, `task_id` FK to tasks with
  cascade, `position` 1-3), unique (`local_date`, `task_id`) and
  (`local_date`, `position`), index on `local_date`.
- `app_settings` (`name` PK, `value`, `updated_at_utc_ms`).

Fixture `test/fixtures/database/v2_schema.sql` was dumped from a fresh v2
database before the change. `migration_v2_test.dart` checks v2 to v3
(every old value kept, NULL reminders, new tables usable, keys and
cascade, same schema as a fresh install). `migration_test.dart` still
checks v1 to the current version.

## 4. Theme and spacing (section 3)

- `buildAppTheme(Brightness)` in `lib/app/theme.dart`: Material 3 from a
  teal seed, flat cards (`surfaceContainerLow`, no elevation), floating
  snack bars. `MaterialApp` gets `theme`, `darkTheme` and `themeMode` from
  `themeModeProvider` (Settings, system by default).
- `AppSpacing` in `lib/shared/theme/app_spacing.dart` (4, 8, 12, 16, 24 and
  88 for FAB clearance). Existing literal paddings were replaced one for
  one, so layouts did not change.

## 5. Today (section 4)

Order: date, progress, Now / Next, Quick Capture (with "N in Inbox"),
overdue notice, today's priorities, schedule, tasks, habits. App bar:
Inbox and Settings.

- `findNowOrNext` (dashboard domain): the entry running now (the one that
  started last when several overlap), else the next one today, else none.
  `NowNextCard` rebuilds every minute.
- `TodayOverdueNotice` (tasks): count of open tasks due before today with
  a link to Tasks. It does not list them and does not blame.
- `TodayPrioritiesSection` (review): tasks picked in yesterday's wrap-up.
  Each block hides itself when empty; errors are shown by the sections
  that own the data.

## 6. Quick Capture / Inbox (section 5)

- Domain: `normalizeCaptureContent` (trim, 1-1000), `captureToTaskInput`
  (first line up to 200 characters is the title; the full text becomes the
  description when it is longer). Use cases `CreateCapture`,
  `SetCaptureStatus`, `DeleteCapture`, `ConvertCaptureToTask`,
  `WatchCaptures`.
- Converting creates the task first and deletes the capture after. If the
  delete fails, both stay and the error is shown; nothing is lost.
- `/capture` is a `BottomSheetPage` (`lib/shared/widgets`) with one text
  field. It shows "Saved to Inbox" after saving. `/inbox` lists Inbox and
  Notes with Convert to task (snack bar with Edit), Keep as note / Move to
  Inbox and Delete (with confirmation).

## 7. Daily Wrap-up and priorities (section 6)

- Domain: `SaveDailyNote` (trim, empty is null, one note per day),
  `SetDailyPriorities` (at most 3, no duplicates, in order).
  `RescheduleTask` (tasks domain) moves an open task's due date and keeps
  everything else; done and archived tasks are rejected.
- `/wrap-up` (from the Review tab): done today, still open (due today or
  earlier) with a one-tap "Tomorrow", Inbox count, a note saved after one
  second of no typing and on leave, and checkboxes to pick up to three
  priorities for tomorrow. Nothing is required.

## 8. Rolling Review (section 7)

`calculateRollingSummary` (review domain) over `rollingPeriod(today, N)`
with N from Settings (2-7, default 3): tasks completed in the period (by
`completedAt`), overdue open tasks, other open tasks, and per habit the
planned, done and skipped days from its start date. `/rolling-review`
lists them, with Reschedule (date picker) for overdue tasks and the Inbox
actions for captures. "Moved many times" and "schedule done or missed" are
not shown: that data is not recorded (requirement 7.4).

## 9. Local Reminders (section 8)

- Packages: `flutter_local_notifications` 22.3, `timezone` 0.11,
  `flutter_timezone` 5.1. Android: core library desugaring enabled in
  `android/app/build.gradle.kts`, `RECEIVE_BOOT_COMPLETED` and the
  plugin's receivers in the manifest. `POST_NOTIFICATIONS` comes from the
  plugin. No exact-alarm permission: alarms are inexact and may arrive a
  few minutes late.
- `planReminders` (pure domain) turns active entries and settings into
  `PlannedReminder`s:
  - recurring entries repeat weekly on their weekday at start minus the
    offset (an offset before midnight moves to the day before);
  - one-time entries fire once, only in the future;
  - Daily Wrap-up is daily, Weekly Review is on Sundays, Rolling Review is
    planned for the next 4 dates whose day number is a multiple of N;
  - anything inside the quiet hours is left out;
  - ids are stable FNV-1a hashes, so planning again never duplicates;
  - with "hide event names" the title is "LifeOS reminder".
- `LocalNotificationScheduler` (data) cancels all and schedules the plan
  with `zonedSchedule` in the device time zone (repeats use
  `DateTimeComponents`, so DST is handled by the plugin). Snooze schedules
  one copy 10 minutes later (also from a background isolate); Skip
  dismisses. A schedule entry has no done state, so there is no Done
  action.
- `reminderSyncProvider` (listened to by the app root) re-plans on every
  start and every schedule or settings change, skips an unchanged plan,
  asks for the notification permission the first time there is something
  to remind, and reports scheduling errors to Flutter's error handler.
- Without permission the app works the same; `/settings/reminders` says
  notifications are off and how to turn them on.

## 10. Settings (section 9)

`AppSettings` (settings domain) is stored as key/value rows. Missing or
unreadable values fall back to the defaults. `/settings`: theme mode,
Rolling Review length, a link to `/settings/reminders` (review reminders,
quiet hours, hide event names, permission status) and the backup section.

## 11. Backup (section 1)

- Export: `VACUUM INTO` a temp file (a consistent copy while the database
  stays open), then the system "save as" dialog (`file_picker` 13.5).
- Restore: pick a file, copy it to a temp file and check it with
  `sqlite3` read-only: `quick_check` is ok, the six base tables exist and
  `user_version` is 1 to the current version. After the user confirms:
  close the database (`AppDatabase.closeOnce`), copy the current file to
  `lifeos.before-restore.sqlite`, replace `lifeos.sqlite` and invalidate
  `appDatabaseProvider`. The reopened database runs migrations for older
  backups.
- `sqlite3` moved from dev to normal dependencies (it was already used by
  drift at runtime). `file_picker` brings `http` in as a transitive
  dependency; LifeOS code never uses it and the app has no INTERNET
  permission.

## 12. Tests

- Domain: capture rules and use cases, Now / Next, rolling summary,
  wrap-up use cases, reschedule, schedule reminder input, settings and
  quiet hours, reminder planner.
- Data: capture, daily review and settings repositories, migrations from
  both fixtures, backup export/restore round trip (including older and
  newer backups and non-LifeOS files), 1000 tasks and a year of habit logs.
- Widget: capture flow and Inbox, Today next actions and priorities,
  Daily Wrap-up, Rolling Review, Settings (dark theme, cadence, permission
  denied, wrap-up reminder, event reminder from the schedule form), and
  every screen on five sizes, two text scales and in dark mode.
- Not automatable here: notification delivery, snooze from the
  notification, reboot, the permission dialog and the system file
  dialogs. These need a real device (tasks, Phase 10).
