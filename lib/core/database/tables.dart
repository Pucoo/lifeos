import 'package:drift/drift.dart';

/// Task priority levels.
/// Stored as text in the database to keep the schema self-describing.
class TaskPriority {
  static const low = 'low';
  static const medium = 'medium';
  static const high = 'high';
}

/// Task lifecycle states.
class TaskStatus {
  static const todo = 'todo';
  static const inProgress = 'inProgress';
  static const done = 'done';
  static const archived = 'archived';
}

/// Habit log outcome for a given day.
class HabitLogStatus {
  static const completed = 'completed';
  static const skipped = 'skipped';
}

/// A user task. `area` is a free-form text label (e.g. "work", "learning").
/// There is no separate Areas table in the approved schema (design.md),
/// so this stays a plain column instead of a foreign key.
@TableIndex(name: 'idx_tasks_due_date', columns: {#dueDateUtcMs})
@TableIndex(name: 'idx_tasks_status', columns: {#status})
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  TextColumn get priority =>
      text().withDefault(const Constant(TaskPriority.medium))();
  TextColumn get area => text().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant(TaskStatus.todo))();
  // UTC millisecondsSinceEpoch. Nullable: a task may have no due date.
  IntColumn get dueDateUtcMs => integer().nullable()();
  IntColumn get createdAtUtcMs => integer()();
  IntColumn get updatedAtUtcMs => integer()();
  // UTC millisecondsSinceEpoch of the last transition to `done`. Added in
  // schema version 2. Declared last because ALTER TABLE ADD COLUMN appends,
  // so upgraded and fresh databases keep the same column order. Null for
  // tasks completed before version 2 (no value is fabricated).
  IntColumn get completedAtUtcMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A schedule entry. Either a weekly recurring event (dayOfWeek set,
/// specificDateLocal null) or a one-time event (specificDateLocal set,
/// dayOfWeek null).
///
/// Time of day is stored as minute-of-day (0-1439) in local time, per
/// design.md section 5.
@TableIndex(name: 'idx_schedule_day_of_week', columns: {#dayOfWeek})
@TableIndex(name: 'idx_schedule_specific_date', columns: {#specificDateLocal})
class ScheduleEntries extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();

  // ISO weekday convention: Monday = 1 ... Sunday = 7. Null for one-time events.
  IntColumn get dayOfWeek => integer().nullable()();

  // Local calendar date "yyyy-MM-dd". Null for recurring events.
  TextColumn get specificDateLocal => text().nullable()();

  IntColumn get startMinuteOfDay => integer()();
  IntColumn get endMinuteOfDay => integer()();

  BoolColumn get isRecurring => boolean()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get createdAtUtcMs => integer()();
  IntColumn get updatedAtUtcMs => integer()();

  // Minutes before the start to remind (0, 5, 10 or 15). Null means no
  // reminder. Added in schema version 3, declared last so upgraded and
  // fresh databases keep the same column order. Existing rows get NULL.
  IntColumn get reminderOffsetMinutes => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A habit the user wants to track.
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get createdAtUtcMs => integer()();
  IntColumn get updatedAtUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Weekdays a habit is scheduled on. One row per (habit, weekday).
/// ISO weekday convention: Monday = 1 ... Sunday = 7.
@TableIndex(name: 'idx_habit_schedule_days_habit', columns: {#habitId})
class HabitScheduleDays extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  IntColumn get weekday => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, weekday},
  ];
}

/// A completion or skip record for a habit on a specific local date.
@TableIndex(name: 'idx_habit_logs_habit', columns: {#habitId})
@TableIndex(name: 'idx_habit_logs_local_date', columns: {#localDate})
class HabitLogs extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  // Local calendar date "yyyy-MM-dd".
  TextColumn get localDate => text()();
  TextColumn get status => text()();
  IntColumn get loggedAtUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, localDate},
  ];
}

/// A weekly review entry. `weekStartLocal` is the local date (Monday) that
/// starts the reviewed week, formatted "yyyy-MM-dd".
class WeeklyReviews extends Table {
  TextColumn get id => text()();
  TextColumn get weekStartLocal => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAtUtcMs => integer()();
  IntColumn get updatedAtUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {weekStartLocal},
  ];
}

/// Capture states (schema version 3).
class CaptureStatus {
  static const inbox = 'inbox';
  static const note = 'note';
}

/// A quick capture (schema version 3): free text saved to the Inbox and
/// processed later. Converting it to a task removes the capture.
@DataClassName('Capture')
@TableIndex(name: 'idx_captures_status', columns: {#status})
class Captures extends Table {
  TextColumn get id => text()();
  TextColumn get content => text().withLength(min: 1, max: 1000)();
  TextColumn get status =>
      text().withDefault(const Constant(CaptureStatus.inbox))();
  IntColumn get createdAtUtcMs => integer()();
  IntColumn get updatedAtUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The Daily Wrap-up note of one local day (schema version 3).
@DataClassName('DailyNote')
class DailyNotes extends Table {
  TextColumn get id => text()();
  // Local calendar date "yyyy-MM-dd".
  TextColumn get localDate => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAtUtcMs => integer()();
  IntColumn get updatedAtUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {localDate},
  ];
}

/// Up to three priority tasks picked for one local day (schema version 3).
/// Removed with the task.
@DataClassName('DailyPriority')
@TableIndex(name: 'idx_daily_priorities_local_date', columns: {#localDate})
class DailyPriorities extends Table {
  TextColumn get id => text()();
  // Local calendar date "yyyy-MM-dd" the priority is for.
  TextColumn get localDate => text()();
  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  // 1 to 3.
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {localDate, taskId},
    {localDate, position},
  ];
}

/// App settings as key/value text pairs (schema version 3). The settings
/// feature maps keys to typed values with defaults.
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();
  IntColumn get updatedAtUtcMs => integer()();

  @override
  Set<Column> get primaryKey => {name};
}
