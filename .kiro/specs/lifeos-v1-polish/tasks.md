# LifeOS 1.0 Polish Tasks

Rules: run `dart format`, `flutter analyze` and `flutter test` after each
phase. Build steps are run by the owner only.

## Phase 0: Owner decisions and docs
- [x] Remove `docs/weekly-routine.md`; handoff schedule is the source of
      truth (D-01, requirements Appendix A).
- [x] Update `.kiro/steering/product.md` with the 1.0 scope (D-02).
- [x] Create this spec.
- [x] Owner approves the proposed details, schema v3 and the packages
      (D-06: "do both and finish the plan").

## Phase 1: Data safety, part 1
- [x] Auto Backup: no change, owner keeps the system default (D-03).
- [x] Rewrite `tool/seed_routine_data.dart` from Appendix A, add
      `--replace-previous-seed`, update `test/tool/seed_routine_test.dart`
      (requirement 2.1, design 3). Old seed kept in
      `tool/seed_routine_legacy.dart` for its ids.

## Phase 2: Theme and consistency
- [x] Light and dark themes, system mode by default (requirement 3.1).
- [x] `AppSpacing` constants replace literal paddings (requirement 3.2).
- [x] Screen size checks cover the new screens and dark mode.

## Phase 3: Today
- [x] Now / Next block (requirement 4.2).
- [x] Overdue count with link to Tasks (requirement 4.3).
- [x] Inbox and Settings in the app bar; Quick Capture on Today.

## Phase 4: Schema v3
- [x] `test/fixtures/database/v2_schema.sql` dumped from a fresh v2
      database before the change.
- [x] `Captures`, `DailyNotes`, `DailyPriorities`, `AppSettings` and
      `schedule_entries.reminder_offset_minutes` in version 3; Drift code
      regenerated.
- [x] Migration tests v1 to v3 and v2 to v3.

## Phase 5: Quick Capture / Inbox
- [x] Capture domain, repository, use cases and tests.
- [x] `/capture` bottom sheet from Today, Tasks and the Inbox.
- [x] Inbox screen: convert to task, keep as note, move back, delete;
      Notes filter.

## Phase 6: Daily Wrap-up
- [x] Wrap-up screen: done today, still open, Inbox, note.
- [x] Move to tomorrow and pick up to 3 priorities.
- [x] Tomorrow's priorities shown first on Today.

## Phase 7: Settings and backup
- [x] Settings screen with theme mode and review cadence.
- [x] Export database (`file_picker`).
- [x] Restore with checks and a safety copy; older backups are migrated.
- [x] Round-trip test: export, change, restore, data equal.

## Phase 8: Rolling Review
- [x] Rolling summary domain function and tests.
- [x] Rolling Review screen with reschedule and Inbox actions.

## Phase 9: Local Reminders
- [x] Reminder offset on the schedule form.
- [x] `planReminders` with tests (quiet hours, weekday times, midnight,
      one-time, review cadence, stable ids).
- [x] `LocalNotificationScheduler`, re-planned on start and on every
      change; boot receiver in the manifest.
- [x] Review reminders, quiet hours and hidden names in
      `/settings/reminders`.
- [x] Permission denied flow (the app works the same and explains it).
- [ ] Manual device check: delivery, snooze, skip, reboot, permission
      denied, time zone change.

## Phase 10: Release QA
- [x] Larger data set test (1000 tasks, a year of habit logs).
- [x] flutter analyze and flutter test pass.
- [ ] Build Android release (owner only, not run by Kiro). The build now
      also needs core library desugaring (added) and the new plugins.
- [ ] Manual device check of export and restore with the system dialogs.
- [ ] Owner uses the app daily for one week and records issues.

## Not in this plan
- Requirement 2.3, schedule exceptions (Proposed, needs its own design).
