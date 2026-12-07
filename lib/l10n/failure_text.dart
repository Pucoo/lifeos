import 'package:flutter/widgets.dart';

import '../core/failures/failure.dart';
import 'l10n.dart';

/// The translated text of [failure], or its English message when the code
/// is unknown or an argument it needs is missing.
String failureText(AppLocalizations l10n, Failure failure) {
  try {
    return _translate(l10n, failure) ?? failure.message;
  } on _MissingArg {
    return failure.message;
  }
}

String? _translate(AppLocalizations l10n, Failure failure) {
  final args = failure.args;
  int number(String name) => switch (args[name]) {
    final int value => value,
    _ => throw const _MissingArg(),
  };
  String text(String name) => switch (args[name]) {
    final String value => value,
    _ => throw const _MissingArg(),
  };

  return switch (failure.code) {
    'database.duplicate' => l10n.failureDatabaseDuplicate,

    'task.notFound' => l10n.failureTaskNotFound,
    'task.loadFailed' => l10n.failureTaskLoadFailed,
    'task.loadOneFailed' => l10n.failureTaskLoadOneFailed,
    'task.areasLoadFailed' => l10n.failureTaskAreasLoadFailed,
    'task.saveFailed' => l10n.failureTaskSaveFailed,
    'task.duplicateId' => l10n.failureTaskDuplicateId,
    'task.changedMeanwhile' => l10n.failureTaskChangedMeanwhile,
    'task.statusUpdateFailed' => l10n.failureTaskStatusUpdateFailed,
    'task.storedStatusInvalid' => l10n.failureTaskStoredStatusInvalid,
    'task.storedPriorityInvalid' => l10n.failureTaskStoredPriorityInvalid,
    'task.titleRequired' => l10n.failureTaskTitleRequired,
    'task.titleTooLong' => l10n.failureTaskTitleTooLong(number('max')),
    'task.areaTooLong' => l10n.failureTaskAreaTooLong(number('max')),
    'task.alreadyInStatus' => l10n.failureTaskAlreadyInStatus(text('status')),
    'task.statusChangeNotAllowed' => l10n.failureTaskStatusChangeNotAllowed(
      text('from'),
      text('to'),
    ),
    'task.onlyArchivedRestorable' => l10n.failureTaskOnlyArchivedRestorable,
    'task.archivedNotEditable' => l10n.failureTaskArchivedNotEditable,
    'task.onlyOpenReschedulable' => l10n.failureTaskOnlyOpenReschedulable,

    'habit.notFound' => l10n.failureHabitNotFound,
    'habit.loadFailed' => l10n.failureHabitLoadFailed,
    'habit.loadOneFailed' => l10n.failureHabitLoadOneFailed,
    'habit.saveFailed' => l10n.failureHabitSaveFailed,
    'habit.duplicateId' => l10n.failureHabitDuplicateId,
    'habit.removeFailed' => l10n.failureHabitRemoveFailed,
    'habit.logsLoadFailed' => l10n.failureHabitLogsLoadFailed,
    'habit.logSaveFailed' => l10n.failureHabitLogSaveFailed,
    'habit.logClearFailed' => l10n.failureHabitLogClearFailed,
    'habit.storedLogStatusInvalid' => l10n.failureHabitStoredLogStatusInvalid,
    'habit.storedWeekdayInvalid' => l10n.failureHabitStoredWeekdayInvalid,
    'habit.storedLogDateInvalid' => l10n.failureHabitStoredLogDateInvalid,
    'habit.nameRequired' => l10n.failureHabitNameRequired,
    'habit.nameTooLong' => l10n.failureHabitNameTooLong(number('max')),
    'habit.weekdaysRequired' => l10n.failureHabitWeekdaysRequired,
    'habit.weekdaysInvalid' => l10n.failureHabitWeekdaysInvalid,
    'habit.removed' => l10n.failureHabitRemoved,
    'habit.futureDate' => l10n.failureHabitFutureDate,
    'habit.notScheduled' => l10n.failureHabitNotScheduled,
    'habit.beforeStart' => l10n.failureHabitBeforeStart,
    'habit.removedNotEditable' => l10n.failureHabitRemovedNotEditable,

    'schedule.notFound' => l10n.failureScheduleNotFound,
    'schedule.loadFailed' => l10n.failureScheduleLoadFailed,
    'schedule.loadOneFailed' => l10n.failureScheduleLoadOneFailed,
    'schedule.saveFailed' => l10n.failureScheduleSaveFailed,
    'schedule.duplicateId' => l10n.failureScheduleDuplicateId,
    'schedule.removeFailed' => l10n.failureScheduleRemoveFailed,
    'schedule.storedEntryInvalid' => l10n.failureScheduleStoredEntryInvalid,
    'schedule.reminderOffsetInvalid' =>
      l10n.failureScheduleReminderOffsetInvalid,
    'schedule.weekdayRequired' => l10n.failureScheduleWeekdayRequired,
    'schedule.weeklyWithDate' => l10n.failureScheduleWeeklyWithDate,
    'schedule.dateRequired' => l10n.failureScheduleDateRequired,
    'schedule.oneTimeWithWeekday' => l10n.failureScheduleOneTimeWithWeekday,
    'schedule.titleRequired' => l10n.failureScheduleTitleRequired,
    'schedule.titleTooLong' => l10n.failureScheduleTitleTooLong(number('max')),
    'schedule.startTimeInvalid' => l10n.failureScheduleStartTimeInvalid,
    'schedule.endTimeInvalid' => l10n.failureScheduleEndTimeInvalid,
    'schedule.endBeforeStart' => l10n.failureScheduleEndBeforeStart,
    'schedule.removedNotEditable' => l10n.failureScheduleRemovedNotEditable,

    'capture.notFound' => l10n.failureCaptureNotFound,
    'capture.inboxLoadFailed' => l10n.failureCaptureInboxLoadFailed,
    'capture.loadOneFailed' => l10n.failureCaptureLoadOneFailed,
    'capture.saveFailed' => l10n.failureCaptureSaveFailed,
    'capture.duplicateId' => l10n.failureCaptureDuplicateId,
    'capture.updateFailed' => l10n.failureCaptureUpdateFailed,
    'capture.deleteFailed' => l10n.failureCaptureDeleteFailed,
    'capture.storedInvalid' => l10n.failureCaptureStoredInvalid,
    'capture.contentRequired' => l10n.failureCaptureContentRequired,
    'capture.contentTooLong' => l10n.failureCaptureContentTooLong(
      number('max'),
    ),

    'review.storedNoteDateInvalid' => l10n.failureReviewStoredNoteDateInvalid,
    'review.noteLoadFailed' => l10n.failureReviewNoteLoadFailed,
    'review.noteSaveFailed' => l10n.failureReviewNoteSaveFailed,
    'review.prioritiesLoadFailed' => l10n.failureReviewPrioritiesLoadFailed,
    'review.prioritiesSaveFailed' => l10n.failureReviewPrioritiesSaveFailed,
    'review.weeklyLoadFailed' => l10n.failureReviewWeeklyLoadFailed,
    'review.weeklySaveFailed' => l10n.failureReviewWeeklySaveFailed,
    'review.duplicateId' => l10n.failureReviewDuplicateId,
    'review.storedWeekDateInvalid' => l10n.failureReviewStoredWeekDateInvalid,
    'review.tooManyPriorities' => l10n.failureReviewTooManyPriorities(
      number('max'),
    ),
    'review.priorityPickedTwice' => l10n.failureReviewPriorityPickedTwice,

    'settings.loadFailed' => l10n.failureSettingsLoadFailed,
    'settings.saveFailed' => l10n.failureSettingsSaveFailed,
    'settings.rollingReviewDaysOutOfRange' =>
      l10n.failureSettingsRollingReviewDaysOutOfRange(
        number('min'),
        number('max'),
      ),
    'settings.timeInvalid' => l10n.failureSettingsTimeInvalid,

    'backup.createFailed' => l10n.failureBackupCreateFailed,
    'backup.restoreFailed' => l10n.failureBackupRestoreFailed(text('fileName')),
    'backup.notLifeOs' => l10n.failureBackupNotLifeOs,
    'backup.damaged' => l10n.failureBackupDamaged,
    'backup.newerVersion' => l10n.failureBackupNewerVersion,

    _ => null,
  };
}

/// A failure lacks an argument its translation needs.
class _MissingArg implements Exception {
  const _MissingArg();
}

extension FailureTextContext on BuildContext {
  /// The text to show the user for [failure].
  String failureMessage(Failure failure) => failureText(l10n, failure);
}
