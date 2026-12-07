# LifeOS 1.0 Polish Requirements

Status labels: `Approved` (owner approved), `Proposed` (needs owner
approval before implementation), `Done`.
Priority: P0 data loss / critical, P1 important UX or functionality,
P2 polish, P3 optional.

The MVP requirements in `.kiro/specs/lifeos-mvp/requirements.md` still
apply. This document adds the 1.0 scope.

## 0. Owner decisions

| ID | Decision | Status |
| --- | --- | --- |
| D-01 | The personal schedule in Appendix A (from the project handoff) is the source of truth. `docs/weekly-routine.md` is removed. | Approved |
| D-02 | Scope extended with Quick Capture / Inbox, Daily Wrap-up, Rolling Review, Local Reminders and Settings. `product.md` updated. | Approved |
| D-03 | Android Auto Backup stays on (system default). The owner withdrew the earlier decision to turn it off. | Approved |
| D-04 | Design style: whatever is simplest to build and use. Interpreted as Calm & Minimal on Material 3 defaults, no custom design system. | Approved |
| D-05 | Today combines an overview and the next actions. | Approved |
| D-06 | The owner asked to do both theme items and finish the plan. Read as approval of the proposed details, schema v3, `file_picker` and the notification packages. | Approved |
| D-07 | Schema changes ship as one version 3 (no separate version 4), since nothing was released in between. | Approved (by D-06) |

## 1. Data Safety (P0)

### Requirement 1.1 (Approved)
Android Auto Backup is left at the system default (on). The app itself
sends no data anywhere. The system may include the database in the
owner's device backup, depending on the device settings. No change.

### Requirement 1.2 (Done, P0)
The user shall be able to export the database to a file they choose,
from Settings.

AC-1: Given data in the app, when the user exports, then a single file is
written to the chosen location and the app reports success.
AC-2: Given the export fails (no space, permission denied, cancelled),
then the app shows an understandable message and the database is
unchanged.

### Requirement 1.3 (Done, P0)
The user shall be able to restore from an exported file.

AC-1: Before restoring, the app asks for confirmation and states that the
current data will be replaced.
AC-2: The current database is copied to an automatic safety backup before
it is replaced.
AC-3: A file that is not a LifeOS database, or has a newer schema version
than the app, is rejected and the current data is unchanged.
AC-4: A file with an older schema version is migrated on open and its data
is preserved.
AC-5: After restore the app shows the restored data without reinstalling.

## 2. Personal Schedule Template (P0)

### Requirement 2.1 (Done, P0)
The routine seed (`tool/seed_routine_data.dart`) shall match Appendix A.
It remains a developer tool. The routine is not hard-coded in the app.

### Requirement 2.2 (Done, P1)
Seed habits: English (Mon to Fri), Reading (every day), Daily meal prep
(Sun to Fri). Wake-up and sleep are not separate entries; the day tables
already contain the morning and bedtime blocks.

### Requirement 2.3 (Proposed, P2, not started)
The user shall be able to skip or move a single occurrence of a recurring
event without editing the whole series (schedule exceptions). Not in the
1.0 task list; needs its own design (new table and Today/Schedule
changes).

## 3. UI Consistency (P2)

### Requirement 3.1 (Done, P2)
The app shall support light and dark themes and follow the system setting.

### Requirement 3.2 (Done, P2)
Screens shall use the same spacing, AppBar, card and button styles,
taken from the Material 3 theme instead of per-screen values.

### Requirement 3.3 (Done, P2)
Every screen shall keep the existing loading, error (with retry), empty
and success states and stay readable at 2x text scale in both themes.

## 4. Today (P1)

### Requirement 4.1 (Done, P1)
Today shall combine an overview (date, progress) with next actions.

### Requirement 4.2 (Done, P1)
A "Now / Next" block shall show the schedule entry happening now, or the
next one today. When nothing is left today it shows a calm message.

### Requirement 4.3 (Done, P1)
Today shall show the number of overdue open tasks with a link to the Tasks
screen. Overdue tasks are not listed one by one on Today and the text does
not blame the user.

### Requirement 4.4 (Done, P1)
Today shall have a visible Quick Capture action (see section 5) and a link
to the Inbox when it has unprocessed items.

## 5. Quick Capture / Inbox (P1)

### Requirement 5.1 (Done, P1)
The user shall be able to save a capture with only one text field.
Area, priority, due date and type are not required.

### Requirement 5.2 (Done, P1)
Captures shall be saved locally in an Inbox and survive app restart.

### Requirement 5.3 (Done, P1)
The user shall be able to process a capture later: convert it to a task
(title prefilled, no retyping), keep it as a note, or delete it.

### Requirement 5.4 (Done, P1)
Capture text is trimmed. Empty text is rejected. Maximum 1000 characters.
When converted to a task, the first line (at most 200 characters) becomes
the title and the full text becomes the description if it is longer.

### Requirement 5.5 (Done, P1)
Quick Capture shall open from Today and from the Tasks screen. A processed
capture leaves the Inbox; kept notes are listed in a separate Notes
filter.

## 6. Daily Wrap-up (P1)

### Requirement 6.1 (Done, P1)
A Daily Wrap-up screen shall show for the current local day: tasks done
today, open tasks due today or overdue, unprocessed captures and a field
for a short note.

### Requirement 6.2 (Done, P1)
The user shall be able to move an open task to tomorrow in one action and
pick 1 to 3 tasks as tomorrow's priorities.

### Requirement 6.3 (Done, P1)
No question is mandatory. Leaving the screen saves what was entered.

### Requirement 6.4 (Done, P1)
Tomorrow's priorities are shown at the top of Today's task section on the
next day.

## 7. Rolling Review (P2)

### Requirement 7.1 (Done, P2)
A Rolling Review shall summarize the last N days (default 3, adjustable
2 to 7): tasks done, tasks overdue, open tasks, unprocessed captures and
habit logs in the period.

### Requirement 7.2 (Done, P2)
From the Rolling Review the user can convert captures to tasks and set new
due dates directly.

### Requirement 7.3 (Done, P2)
Weekly Review keeps working independently.

### Requirement 7.4 (Done)
"Tasks moved many times" and "schedule done or missed" are out of scope for
1.0: the app does not record that data today.

## 8. Local Reminders (P2)

### Requirement 8.1 (Done, P2)
The user can turn a reminder on or off per schedule entry, with an offset
of 0, 5, 10 or 15 minutes before start. Turning it off keeps the entry.

### Requirement 8.2 (Done, P2)
Reminders use the time of the entry for that weekday and update when the
entry is edited, deactivated or deleted.

### Requirement 8.3 (Done, P2)
Quiet hours (default 23:00 to 06:00, adjustable) suppress reminders.

### Requirement 8.4 (Done, P2)
Reminder actions: Done (where it applies), Snooze (10 minutes), Skip.
A reminder fires once per occurrence and never repeats endlessly.
As built: Snooze and Skip. Schedule entries and reviews have no done state,
so Done does not apply to any reminder in 1.0.

### Requirement 8.5 (Done, P2)
Daily Wrap-up (default 22:00), Rolling Review and Weekly Review (default
Sunday 19:15) reminders can be turned on, moved or off in Settings.

### Requirement 8.6 (Done, P2)
Without notification permission the app works normally and Settings
explains how to enable it.

### Requirement 8.7 (Done, P2)
Notifications show only the entry title by default. A setting can hide the
title ("LifeOS reminder").

### Requirement 8.8 (Done, P2)
Recurring times are computed in local time and stay correct after a
timezone or DST change and after device restart.

## 9. Settings (P2)

### Requirement 9.1 (Done, P2)
A Settings screen, reachable from Today, shall hold reminder groups, quiet
hours, review cadence, backup export and restore, and theme mode.

### Requirement 9.2 (Done, P2)
Settings are stored locally and survive restart.

## 10. Release Readiness (P1)

### Requirement 10.1 (In Progress, P1)
`flutter analyze` and `flutter test` pass (done). The release build is run
by the owner (open).

### Requirement 10.2 (In Progress, P1)
The app is checked on a real device: offline, restart, a larger data set
(for example 1000 tasks and a year of habit logs), and notification
permission denied.

## Appendix A. Personal schedule template (D-01)

All times are a starting template and can be edited in the app.

Fixed frame: wake 06:00, sleep 23:00, work Mon to Fri 08:00 to 18:00,
travel about 20 minutes. Saturday afternoon and Sunday are preferred rest.
If Saturday morning is a work day, personal activities are not moved to the
afternoon.

### Monday: football

| Time | Activity |
| --- | --- |
| 06:00-06:30 | Wake up, personal hygiene |
| 06:30-07:00 | English |
| 07:00-07:40 | Breakfast, get ready |
| 07:40-08:00 | Travel |
| 08:00-12:00 | Work |
| 12:00-13:00 | Lunch, rest |
| 13:00-17:30 | Work |
| 17:30-18:00 | Travel, get ready |
| 18:00-19:30 | Football |
| 19:30-20:15 | Home, shower, dinner |
| 20:15-20:45 | Daily meal prep for Tuesday |
| 20:45-21:15 | Rest |
| 21:15-21:45 | Light reading |
| 21:45-22:30 | Prepare for tomorrow, relax |
| 22:30-23:00 | Personal hygiene, get ready for bed |

### Tuesday: coding

| Time | Activity |
| --- | --- |
| 06:00-06:30 | Wake up |
| 06:30-07:00 | English |
| 07:00-07:40 | Breakfast |
| 07:40-08:00 | Travel |
| 08:00-12:00 | Work |
| 12:00-13:00 | Lunch, rest |
| 13:00-18:00 | Work |
| 18:00-18:30 | Travel |
| 18:30-19:00 | Dinner |
| 19:00-19:30 | Daily meal prep for Wednesday |
| 19:30-20:45 | Coding / LifeOS |
| 20:45-21:15 | Reading |
| 21:15-22:00 | Free time |
| 22:00-22:30 | Prepare for tomorrow |
| 22:30-23:00 | Relax, personal hygiene |

### Wednesday: badminton

| Time | Activity |
| --- | --- |
| 06:00-06:30 | Wake up |
| 06:30-07:00 | English |
| 07:00-07:40 | Breakfast |
| 07:40-08:00 | Travel |
| 08:00-12:00 | Work |
| 12:00-13:00 | Lunch, rest |
| 13:00-17:00 | Work |
| 17:00-17:30 | Travel, get ready |
| 17:30-19:30 | Badminton |
| 19:30-20:15 | Home, shower, dinner |
| 20:15-20:45 | Daily meal prep for Thursday |
| 20:45-21:15 | Rest |
| 21:15-21:45 | Light reading |
| 21:45-22:30 | Prepare for tomorrow, relax |
| 22:30-23:00 | Personal hygiene, get ready for bed |

### Thursday: content

| Time | Activity |
| --- | --- |
| 06:00-06:30 | Wake up |
| 06:30-07:00 | English |
| 07:00-07:40 | Breakfast |
| 07:40-08:00 | Travel |
| 08:00-12:00 | Work |
| 12:00-13:00 | Lunch, rest |
| 13:00-18:00 | Work |
| 18:00-18:30 | Travel |
| 18:30-19:00 | Dinner |
| 19:00-19:30 | Daily meal prep for Friday |
| 19:30-20:45 | TikTok / YouTube: ideas, script or editing |
| 20:45-21:15 | Reading |
| 21:15-22:00 | Free time |
| 22:00-22:30 | Prepare for tomorrow |
| 22:30-23:00 | Relax, personal hygiene |

### Friday: wrap-up and relax

| Time | Activity |
| --- | --- |
| 06:00-06:30 | Wake up |
| 06:30-07:00 | English |
| 07:00-08:00 | Breakfast, get ready, travel |
| 08:00-12:00 | Work |
| 12:00-13:00 | Lunch, rest |
| 13:00-18:00 | Work |
| 18:00-18:30 | Travel |
| 18:30-19:00 | Dinner |
| 19:00-19:30 | Daily meal prep for Saturday (if needed) |
| 19:30-20:00 | Review the work week |
| 20:00-22:30 | Entertainment, rest |
| 22:30-23:00 | Get ready for bed |

### Saturday: flexible

| Time | Activity |
| --- | --- |
| 06:00-07:00 | Wake up, breakfast |
| 07:00-12:00 | Work if needed / personal learning |
| 12:00-13:30 | Lunch, rest |
| 13:30-18:00 | Personal time, relax |
| 18:00-18:30 | Dinner |
| 18:30-19:00 | Prepare food for Sunday (if needed) |
| 19:00-22:30 | Free time, entertainment |

### Sunday: reset for the new week

| Time | Activity |
| --- | --- |
| 06:00-07:00 | Wake up, breakfast |
| 07:00-09:00 | Reading / personal activities |
| 09:00-11:00 | Learning or creating (optional) |
| 11:00-13:30 | Lunch, rest |
| 13:30-17:00 | Personal time, rest |
| 17:00-18:00 | Check food, prepare ingredients |
| 18:00-18:45 | Dinner |
| 18:45-19:15 | Daily meal prep for Monday |
| 19:15-20:00 | Weekly Review |
| 20:00-20:30 | Plan the new week |
| 20:30-22:30 | Relax |

### Default reminders (all off until the user enables them)

| When | Reminder |
| --- | --- |
| 06:30 weekdays | English |
| Before sports | Football (Mon), Badminton (Wed) |
| Per day | Daily meal prep, at that day's time |
| 19:30 Tuesday | Coding |
| 19:30 Thursday | Content |
| About 22:00 | Daily Wrap-up |
| Every 3 days | Rolling Review |
| 19:15 Sunday | Weekly Review |
