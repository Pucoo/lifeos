import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_errors.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:lifeos/features/capture/domain/entities/capture_rules.dart';
import 'package:lifeos/features/habits/domain/entities/habit_input.dart';
import 'package:lifeos/features/review/domain/entities/daily_note.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_input.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/entities/task_input.dart';
import 'package:lifeos/l10n/failure_text.dart';
import 'package:lifeos/l10n/gen/app_localizations.dart';

/// One failure per code, with the English message and args of its throw
/// site.
final _failures = <Failure>[
  const DuplicateFailure(
    'This record already exists.',
    code: duplicateRecordCode,
  ),

  const NotFoundFailure('This task no longer exists.', code: 'task.notFound'),
  const DatabaseFailure('Could not load tasks.', code: 'task.loadFailed'),
  const DatabaseFailure('Could not load the task.', code: 'task.loadOneFailed'),
  const DatabaseFailure('Could not load areas.', code: 'task.areasLoadFailed'),
  const DatabaseFailure('Could not save the task.', code: 'task.saveFailed'),
  const DuplicateFailure(
    'A task with this id already exists.',
    code: 'task.duplicateId',
  ),
  const ValidationFailure(
    'This task was changed in the meantime. Please try again.',
    code: 'task.changedMeanwhile',
  ),
  const DatabaseFailure(
    'Could not update the task status.',
    code: 'task.statusUpdateFailed',
  ),
  const DatabaseFailure(
    'A saved task has an unknown status.',
    code: 'task.storedStatusInvalid',
  ),
  const DatabaseFailure(
    'A saved task has an unknown priority.',
    code: 'task.storedPriorityInvalid',
  ),
  const ValidationFailure('Title is required.', code: 'task.titleRequired'),
  const ValidationFailure(
    'Title must be at most $taskTitleMaxLength characters.',
    code: 'task.titleTooLong',
    args: {'max': taskTitleMaxLength},
  ),
  const ValidationFailure(
    'Area must be at most $taskAreaMaxLength characters.',
    code: 'task.areaTooLong',
    args: {'max': taskAreaMaxLength},
  ),
  for (final status in TaskStatus.values)
    ValidationFailure(
      'This task is already ${status.label}.',
      code: 'task.alreadyInStatus',
      args: {'status': status.name},
    ),
  for (final from in TaskStatus.values)
    for (final to in TaskStatus.values)
      if (from != to)
        ValidationFailure(
          'A task cannot move from ${from.label} to ${to.label}.',
          code: 'task.statusChangeNotAllowed',
          args: {'from': from.name, 'to': to.name},
        ),
  const ValidationFailure(
    'Only archived tasks can be restored.',
    code: 'task.onlyArchivedRestorable',
  ),
  const ValidationFailure(
    'Archived tasks cannot be edited. Restore the task first.',
    code: 'task.archivedNotEditable',
  ),
  const ValidationFailure(
    'Only open tasks can be rescheduled.',
    code: 'task.onlyOpenReschedulable',
  ),

  const NotFoundFailure('This habit no longer exists.', code: 'habit.notFound'),
  const DatabaseFailure('Could not load habits.', code: 'habit.loadFailed'),
  const DatabaseFailure(
    'Could not load the habit.',
    code: 'habit.loadOneFailed',
  ),
  const DatabaseFailure('Could not save the habit.', code: 'habit.saveFailed'),
  const DuplicateFailure(
    'A habit with this id already exists.',
    code: 'habit.duplicateId',
  ),
  const DatabaseFailure(
    'Could not remove the habit.',
    code: 'habit.removeFailed',
  ),
  const DatabaseFailure(
    'Could not load habit logs.',
    code: 'habit.logsLoadFailed',
  ),
  const DatabaseFailure(
    'Could not save the habit log.',
    code: 'habit.logSaveFailed',
  ),
  const DatabaseFailure(
    'Could not clear the habit log.',
    code: 'habit.logClearFailed',
  ),
  const DatabaseFailure(
    'A saved habit log has an unknown status.',
    code: 'habit.storedLogStatusInvalid',
  ),
  const DatabaseFailure(
    'A saved habit has an invalid weekday.',
    code: 'habit.storedWeekdayInvalid',
  ),
  const DatabaseFailure(
    'A saved habit log has an invalid date.',
    code: 'habit.storedLogDateInvalid',
  ),
  const ValidationFailure('Name is required.', code: 'habit.nameRequired'),
  const ValidationFailure(
    'Name must be at most $habitNameMaxLength characters.',
    code: 'habit.nameTooLong',
    args: {'max': habitNameMaxLength},
  ),
  const ValidationFailure(
    'Choose at least one day of the week.',
    code: 'habit.weekdaysRequired',
  ),
  const ValidationFailure(
    'Days of the week must be Monday to Sunday.',
    code: 'habit.weekdaysInvalid',
  ),
  const ValidationFailure('This habit was removed.', code: 'habit.removed'),
  const ValidationFailure(
    'You can only log today or earlier.',
    code: 'habit.futureDate',
  ),
  const ValidationFailure(
    'This habit is not scheduled on that day.',
    code: 'habit.notScheduled',
  ),
  const ValidationFailure(
    'That day is before the habit was created.',
    code: 'habit.beforeStart',
  ),
  const ValidationFailure(
    'This habit was removed and cannot be edited.',
    code: 'habit.removedNotEditable',
  ),

  const NotFoundFailure(
    'This event no longer exists.',
    code: 'schedule.notFound',
  ),
  const DatabaseFailure(
    'Could not load the schedule.',
    code: 'schedule.loadFailed',
  ),
  const DatabaseFailure(
    'Could not load the event.',
    code: 'schedule.loadOneFailed',
  ),
  const DatabaseFailure(
    'Could not save the event.',
    code: 'schedule.saveFailed',
  ),
  const DuplicateFailure(
    'An event with this id already exists.',
    code: 'schedule.duplicateId',
  ),
  const DatabaseFailure(
    'Could not remove the event.',
    code: 'schedule.removeFailed',
  ),
  const DatabaseFailure(
    'A saved event is not valid.',
    code: 'schedule.storedEntryInvalid',
  ),
  const ValidationFailure(
    'Remind at the start or 5, 10 or 15 minutes before.',
    code: 'schedule.reminderOffsetInvalid',
  ),
  const ValidationFailure(
    'Choose a day of the week.',
    code: 'schedule.weekdayRequired',
  ),
  const ValidationFailure(
    'A weekly event cannot also have a date.',
    code: 'schedule.weeklyWithDate',
  ),
  const ValidationFailure('Choose a date.', code: 'schedule.dateRequired'),
  const ValidationFailure(
    'A one-time event cannot also have a weekday.',
    code: 'schedule.oneTimeWithWeekday',
  ),
  const ValidationFailure('Title is required.', code: 'schedule.titleRequired'),
  const ValidationFailure(
    'Title must be at most $scheduleTitleMaxLength characters.',
    code: 'schedule.titleTooLong',
    args: {'max': scheduleTitleMaxLength},
  ),
  const ValidationFailure(
    'Start time must be a time of day.',
    code: 'schedule.startTimeInvalid',
  ),
  const ValidationFailure(
    'End time must be a time of day.',
    code: 'schedule.endTimeInvalid',
  ),
  const ValidationFailure(
    'End time must be later than start time.',
    code: 'schedule.endBeforeStart',
  ),
  const ValidationFailure(
    'This event was removed and cannot be edited.',
    code: 'schedule.removedNotEditable',
  ),

  const NotFoundFailure(
    'This capture no longer exists.',
    code: 'capture.notFound',
  ),
  const DatabaseFailure(
    'Could not load the inbox.',
    code: 'capture.inboxLoadFailed',
  ),
  const DatabaseFailure(
    'Could not load the capture.',
    code: 'capture.loadOneFailed',
  ),
  const DatabaseFailure(
    'Could not save the capture.',
    code: 'capture.saveFailed',
  ),
  const DuplicateFailure(
    'A capture with this id already exists.',
    code: 'capture.duplicateId',
  ),
  const DatabaseFailure(
    'Could not update the capture.',
    code: 'capture.updateFailed',
  ),
  const DatabaseFailure(
    'Could not delete the capture.',
    code: 'capture.deleteFailed',
  ),
  const DatabaseFailure(
    'A saved capture is not valid.',
    code: 'capture.storedInvalid',
  ),
  const ValidationFailure(
    'Write something to capture.',
    code: 'capture.contentRequired',
  ),
  const ValidationFailure(
    'A capture can be at most $captureMaxLength characters.',
    code: 'capture.contentTooLong',
    args: {'max': captureMaxLength},
  ),

  const DatabaseFailure(
    'A saved daily note has an invalid date.',
    code: 'review.storedNoteDateInvalid',
  ),
  const DatabaseFailure(
    'Could not load the note.',
    code: 'review.noteLoadFailed',
  ),
  const DatabaseFailure(
    'Could not save the note.',
    code: 'review.noteSaveFailed',
  ),
  const DatabaseFailure(
    'Could not load the priorities.',
    code: 'review.prioritiesLoadFailed',
  ),
  const DatabaseFailure(
    'Could not save the priorities.',
    code: 'review.prioritiesSaveFailed',
  ),
  const DatabaseFailure(
    'Could not load the weekly review.',
    code: 'review.weeklyLoadFailed',
  ),
  const DatabaseFailure(
    'Could not save the notes.',
    code: 'review.weeklySaveFailed',
  ),
  const DuplicateFailure(
    'A review with this id already exists.',
    code: 'review.duplicateId',
  ),
  const DatabaseFailure(
    'A saved weekly review has an invalid date.',
    code: 'review.storedWeekDateInvalid',
  ),
  const ValidationFailure(
    'Pick up to $maxDailyPriorities priorities.',
    code: 'review.tooManyPriorities',
    args: {'max': maxDailyPriorities},
  ),
  const ValidationFailure(
    'A task can be picked only once.',
    code: 'review.priorityPickedTwice',
  ),

  const DatabaseFailure(
    'Could not load the settings.',
    code: 'settings.loadFailed',
  ),
  const DatabaseFailure(
    'Could not save the settings.',
    code: 'settings.saveFailed',
  ),
  const ValidationFailure(
    'The rolling review covers $rollingReviewMinDays to '
    '$rollingReviewMaxDays days.',
    code: 'settings.rollingReviewDaysOutOfRange',
    args: {'min': rollingReviewMinDays, 'max': rollingReviewMaxDays},
  ),
  const ValidationFailure(
    'Times must be a time of day.',
    code: 'settings.timeInvalid',
  ),

  const DatabaseFailure(
    'Could not create the backup.',
    code: 'backup.createFailed',
  ),
  const DatabaseFailure(
    'Could not restore the backup. Your previous data is kept in '
    '$safetyCopyFileName.',
    code: 'backup.restoreFailed',
    args: {'fileName': safetyCopyFileName},
  ),
  const ValidationFailure(
    'This file is not a LifeOS backup.',
    code: 'backup.notLifeOs',
  ),
  const ValidationFailure(
    'This backup file is damaged.',
    code: 'backup.damaged',
  ),
  const ValidationFailure(
    'This backup is from a newer version of LifeOS. Update the app first.',
    code: 'backup.newerVersion',
  ),
];

/// Every failure code written in `lib/` (as `code: '...'` or a `...Code`
/// constant), so a new code without a translation fails this test.
Set<String> _codesInSource() {
  final pattern = RegExp(r"""[cC]ode\s*[:=]\s*'([a-z]+\.[A-Za-z]+)'""");
  return {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File &&
          file.path.endsWith('.dart') &&
          !file.path.contains('${Platform.pathSeparator}l10n'))
        for (final match in pattern.allMatches(file.readAsStringSync()))
          match.group(1)!,
  };
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final vi = lookupAppLocalizations(const Locale('vi'));
  final tableCodes = {for (final failure in _failures) failure.code!};

  test('the table covers every failure code in lib/', () {
    final codes = _codesInSource();
    expect(codes, isNotEmpty);
    expect(codes.difference(tableCodes), isEmpty);
    expect(tableCodes.difference(codes), isEmpty);
  });

  for (final failure in _failures) {
    group('${failure.code} ${failure.args}', () {
      test('English equals the message', () {
        expect(failureText(en, failure), failure.message);
      });

      test('Vietnamese is translated', () {
        final text = failureText(vi, failure);
        expect(text, isNot(failure.message));
        expect(text, isNotEmpty);
      });
    });
  }

  test('a failure without a code shows its message', () {
    const failure = ValidationFailure('Something specific.');
    expect(failureText(vi, failure), 'Something specific.');
  });

  test('an unknown code shows the message', () {
    const failure = DatabaseFailure('Other.', code: 'nothing.known');
    expect(failureText(vi, failure), 'Other.');
  });

  test('a missing argument shows the message', () {
    const failure = ValidationFailure(
      'Title must be at most 200 characters.',
      code: 'task.titleTooLong',
    );
    expect(failureText(vi, failure), failure.message);
  });

  test('task status names read naturally in Vietnamese', () {
    const failure = ValidationFailure(
      'A task cannot move from Archived to Done.',
      code: 'task.statusChangeNotAllowed',
      args: {'from': 'archived', 'to': 'done'},
    );
    expect(
      failureText(vi, failure),
      'Không thể chuyển việc cần làm từ “Đã lưu trữ” sang “Xong”.',
    );
  });
}
