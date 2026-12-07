// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'LifeOS';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDone => 'Done';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSomethingWentWrong => 'Something went wrong.';

  @override
  String get commonUndo => 'Undo';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'System';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get backupExportSubtitle => 'Save a copy of all your data to a file.';

  @override
  String get backupExportTitle => 'Export backup';

  @override
  String get backupPrivacyNote =>
      'Backups stay where you save them. LifeOS does not upload them anywhere. Keep a recent copy outside the phone.';

  @override
  String get backupRestoreConfirm => 'Restore';

  @override
  String get backupRestoreDialogBody =>
      'Your current data will be replaced by the backup. A copy of the current data is kept on the device first.';

  @override
  String get backupRestoreDialogTitle => 'Restore this backup?';

  @override
  String get backupRestoreSubtitle => 'Replace your data with a backup file.';

  @override
  String get backupRestoreTitle => 'Restore backup';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsData => 'Data';

  @override
  String settingsDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsRemindersTileSubtitle =>
      'Review reminders, quiet hours, privacy';

  @override
  String get settingsRemindersTileTitle => 'Reminders and quiet hours';

  @override
  String get settingsReviews => 'Reviews';

  @override
  String get settingsRollingReviewCovers => 'Rolling review covers';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sharedNextWeek => 'Next week';

  @override
  String get sharedPreviousWeek => 'Previous week';

  @override
  String get sharedThisWeek => 'This week';

  @override
  String get sharedUnexpectedError => 'Something went wrong. Please try again.';

  @override
  String get shellTabHabits => 'Habits';

  @override
  String get shellTabReview => 'Review';

  @override
  String get shellTabSchedule => 'Schedule';

  @override
  String get shellTabToday => 'Today';

  @override
  String get failureBackupCreateFailed => 'Could not create the backup.';

  @override
  String get failureBackupDamaged => 'This backup file is damaged.';

  @override
  String get failureBackupNewerVersion =>
      'This backup is from a newer version of LifeOS. Update the app first.';

  @override
  String get failureBackupNotLifeOs => 'This file is not a LifeOS backup.';

  @override
  String failureBackupRestoreFailed(String fileName) {
    return 'Could not restore the backup. Your previous data is kept in $fileName.';
  }

  @override
  String get failureCaptureContentRequired => 'Write something to capture.';

  @override
  String failureCaptureContentTooLong(int max) {
    return 'A capture can be at most $max characters.';
  }

  @override
  String get failureCaptureDeleteFailed => 'Could not delete the capture.';

  @override
  String get failureCaptureDuplicateId =>
      'A capture with this id already exists.';

  @override
  String get failureCaptureInboxLoadFailed => 'Could not load the inbox.';

  @override
  String get failureCaptureLoadOneFailed => 'Could not load the capture.';

  @override
  String get failureCaptureNotFound => 'This capture no longer exists.';

  @override
  String get failureCaptureSaveFailed => 'Could not save the capture.';

  @override
  String get failureCaptureStoredInvalid => 'A saved capture is not valid.';

  @override
  String get failureCaptureUpdateFailed => 'Could not update the capture.';

  @override
  String get failureDatabaseDuplicate => 'This record already exists.';

  @override
  String get failureHabitBeforeStart =>
      'That day is before the habit was created.';

  @override
  String get failureHabitDuplicateId => 'A habit with this id already exists.';

  @override
  String get failureHabitFutureDate => 'You can only log today or earlier.';

  @override
  String get failureHabitLoadFailed => 'Could not load habits.';

  @override
  String get failureHabitLoadOneFailed => 'Could not load the habit.';

  @override
  String get failureHabitLogClearFailed => 'Could not clear the habit log.';

  @override
  String get failureHabitLogSaveFailed => 'Could not save the habit log.';

  @override
  String get failureHabitLogsLoadFailed => 'Could not load habit logs.';

  @override
  String get failureHabitNameRequired => 'Name is required.';

  @override
  String failureHabitNameTooLong(int max) {
    return 'Name must be at most $max characters.';
  }

  @override
  String get failureHabitNotFound => 'This habit no longer exists.';

  @override
  String get failureHabitNotScheduled =>
      'This habit is not scheduled on that day.';

  @override
  String get failureHabitRemoveFailed => 'Could not remove the habit.';

  @override
  String get failureHabitRemoved => 'This habit was removed.';

  @override
  String get failureHabitRemovedNotEditable =>
      'This habit was removed and cannot be edited.';

  @override
  String get failureHabitSaveFailed => 'Could not save the habit.';

  @override
  String get failureHabitStoredLogDateInvalid =>
      'A saved habit log has an invalid date.';

  @override
  String get failureHabitStoredLogStatusInvalid =>
      'A saved habit log has an unknown status.';

  @override
  String get failureHabitStoredWeekdayInvalid =>
      'A saved habit has an invalid weekday.';

  @override
  String get failureHabitWeekdaysInvalid =>
      'Days of the week must be Monday to Sunday.';

  @override
  String get failureHabitWeekdaysRequired =>
      'Choose at least one day of the week.';

  @override
  String get failureReviewDuplicateId =>
      'A review with this id already exists.';

  @override
  String get failureReviewNoteLoadFailed => 'Could not load the note.';

  @override
  String get failureReviewNoteSaveFailed => 'Could not save the note.';

  @override
  String get failureReviewPrioritiesLoadFailed =>
      'Could not load the priorities.';

  @override
  String get failureReviewPrioritiesSaveFailed =>
      'Could not save the priorities.';

  @override
  String get failureReviewPriorityPickedTwice =>
      'A task can be picked only once.';

  @override
  String get failureReviewStoredNoteDateInvalid =>
      'A saved daily note has an invalid date.';

  @override
  String get failureReviewStoredWeekDateInvalid =>
      'A saved weekly review has an invalid date.';

  @override
  String failureReviewTooManyPriorities(int max) {
    return 'Pick up to $max priorities.';
  }

  @override
  String get failureReviewWeeklyLoadFailed =>
      'Could not load the weekly review.';

  @override
  String get failureReviewWeeklySaveFailed => 'Could not save the notes.';

  @override
  String get failureScheduleDateRequired => 'Choose a date.';

  @override
  String get failureScheduleDuplicateId =>
      'An event with this id already exists.';

  @override
  String get failureScheduleEndBeforeStart =>
      'End time must be later than start time.';

  @override
  String get failureScheduleEndTimeInvalid => 'End time must be a time of day.';

  @override
  String get failureScheduleLoadFailed => 'Could not load the schedule.';

  @override
  String get failureScheduleLoadOneFailed => 'Could not load the event.';

  @override
  String get failureScheduleNotFound => 'This event no longer exists.';

  @override
  String get failureScheduleOneTimeWithWeekday =>
      'A one-time event cannot also have a weekday.';

  @override
  String get failureScheduleReminderOffsetInvalid =>
      'Remind at the start or 5, 10 or 15 minutes before.';

  @override
  String get failureScheduleRemoveFailed => 'Could not remove the event.';

  @override
  String get failureScheduleRemovedNotEditable =>
      'This event was removed and cannot be edited.';

  @override
  String get failureScheduleSaveFailed => 'Could not save the event.';

  @override
  String get failureScheduleStartTimeInvalid =>
      'Start time must be a time of day.';

  @override
  String get failureScheduleStoredEntryInvalid => 'A saved event is not valid.';

  @override
  String get failureScheduleTitleRequired => 'Title is required.';

  @override
  String failureScheduleTitleTooLong(int max) {
    return 'Title must be at most $max characters.';
  }

  @override
  String get failureScheduleWeekdayRequired => 'Choose a day of the week.';

  @override
  String get failureScheduleWeeklyWithDate =>
      'A weekly event cannot also have a date.';

  @override
  String get failureSettingsLoadFailed => 'Could not load the settings.';

  @override
  String failureSettingsRollingReviewDaysOutOfRange(int min, int max) {
    return 'The rolling review covers $min to $max days.';
  }

  @override
  String get failureSettingsSaveFailed => 'Could not save the settings.';

  @override
  String get failureSettingsTimeInvalid => 'Times must be a time of day.';

  @override
  String failureTaskAlreadyInStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'todo': 'To do',
      'inProgress': 'In progress',
      'done': 'Done',
      'archived': 'Archived',
      'other': '$status',
    });
    return 'This task is already $_temp0.';
  }

  @override
  String get failureTaskArchivedNotEditable =>
      'Archived tasks cannot be edited. Restore the task first.';

  @override
  String failureTaskAreaTooLong(int max) {
    return 'Area must be at most $max characters.';
  }

  @override
  String get failureTaskAreasLoadFailed => 'Could not load areas.';

  @override
  String get failureTaskChangedMeanwhile =>
      'This task was changed in the meantime. Please try again.';

  @override
  String get failureTaskDuplicateId => 'A task with this id already exists.';

  @override
  String get failureTaskLoadFailed => 'Could not load tasks.';

  @override
  String get failureTaskLoadOneFailed => 'Could not load the task.';

  @override
  String get failureTaskNotFound => 'This task no longer exists.';

  @override
  String get failureTaskOnlyArchivedRestorable =>
      'Only archived tasks can be restored.';

  @override
  String get failureTaskOnlyOpenReschedulable =>
      'Only open tasks can be rescheduled.';

  @override
  String get failureTaskSaveFailed => 'Could not save the task.';

  @override
  String failureTaskStatusChangeNotAllowed(String from, String to) {
    String _temp0 = intl.Intl.selectLogic(from, {
      'todo': 'To do',
      'inProgress': 'In progress',
      'done': 'Done',
      'archived': 'Archived',
      'other': '$from',
    });
    String _temp1 = intl.Intl.selectLogic(to, {
      'todo': 'To do',
      'inProgress': 'In progress',
      'done': 'Done',
      'archived': 'Archived',
      'other': '$to',
    });
    return 'A task cannot move from $_temp0 to $_temp1.';
  }

  @override
  String get failureTaskStatusUpdateFailed =>
      'Could not update the task status.';

  @override
  String get failureTaskStoredPriorityInvalid =>
      'A saved task has an unknown priority.';

  @override
  String get failureTaskStoredStatusInvalid =>
      'A saved task has an unknown status.';

  @override
  String get failureTaskTitleRequired => 'Title is required.';

  @override
  String failureTaskTitleTooLong(int max) {
    return 'Title must be at most $max characters.';
  }

  @override
  String get habitsActionsTooltip => 'Habit actions';

  @override
  String get habitsClear => 'Clear';

  @override
  String habitsClearForTodaySemantic(String name) {
    return 'Clear $name for today';
  }

  @override
  String get habitsClearTodayLog => 'Clear today\'s log';

  @override
  String habitsCompletion(int completed, int scheduled) {
    return '$completed of $scheduled completed';
  }

  @override
  String habitsCompletionWithSkipped(
    int completed,
    int scheduled,
    int skipped,
  ) {
    return '$completed of $scheduled completed, $skipped skipped';
  }

  @override
  String get habitsDetailFallbackTitle => 'Habit';

  @override
  String get habitsEditHabit => 'Edit habit';

  @override
  String get habitsEmptyMessage => 'Tap \"New habit\" to add one.';

  @override
  String get habitsEmptyTitle => 'No habits yet';

  @override
  String get habitsEveryDay => 'Every day';

  @override
  String get habitsFieldDescription => 'Description';

  @override
  String get habitsFieldName => 'Name';

  @override
  String get habitsLogActionsTooltip => 'Log actions';

  @override
  String get habitsMarkCompleted => 'Mark as completed';

  @override
  String habitsMarkCompletedTodaySemantic(String name) {
    return 'Mark $name as completed today';
  }

  @override
  String get habitsMarkSkipped => 'Mark as skipped';

  @override
  String get habitsNewHabit => 'New habit';

  @override
  String get habitsNoScheduledDaysYet => 'No scheduled days yet this week';

  @override
  String get habitsNoneScheduledToday => 'No habits scheduled today.';

  @override
  String get habitsNotFoundMessage => 'It was removed or does not exist.';

  @override
  String get habitsNotFoundTitle => 'Habit not found';

  @override
  String get habitsNotScheduledTodaySemantic => 'Not scheduled today';

  @override
  String get habitsRemove => 'Remove';

  @override
  String get habitsRemoveDialogMessage =>
      'It will no longer appear in your habits. Its history is kept.';

  @override
  String get habitsRemoveDialogTitle => 'Remove habit?';

  @override
  String get habitsRemovedMessage => 'This habit was removed.';

  @override
  String get habitsRepeatsOn => 'Repeats on';

  @override
  String get habitsSkipToday => 'Skip today';

  @override
  String get habitsSkippedToday => 'Skipped today';

  @override
  String get habitsStatusBeforeCreated => 'Before the habit was created';

  @override
  String get habitsStatusCompleted => 'Completed';

  @override
  String get habitsStatusNotLogged => 'Not logged';

  @override
  String get habitsStatusSkipped => 'Skipped';

  @override
  String get habitsStatusUpcoming => 'Upcoming';

  @override
  String get habitsTitle => 'Habits';

  @override
  String get habitsTodaySectionTitle => 'Today\'s habits';

  @override
  String get habitsViewHabits => 'View Habits';

  @override
  String get habitsWeeklyCompletionSemantic => 'Weekly completion';

  @override
  String get remindersActionSkip => 'Skip';

  @override
  String get remindersActionSnooze => 'Snooze 10 min';

  @override
  String get remindersAllow => 'Allow';

  @override
  String get remindersAllowed => 'Notifications are allowed';

  @override
  String get remindersChannelDescription =>
      'Schedule and review reminders you turned on.';

  @override
  String get remindersChannelName => 'Reminders';

  @override
  String get remindersChecking => 'Checking notifications...';

  @override
  String get remindersEventNote =>
      'Event reminders are set on each event in the Schedule. Reminders may arrive a few minutes late to save battery.';

  @override
  String get remindersHideNamesSubtitle => 'Show \"LifeOS reminder\" instead.';

  @override
  String get remindersHideNamesTitle => 'Hide event names in notifications';

  @override
  String get remindersNotifHiddenTitle => 'LifeOS reminder';

  @override
  String remindersNotifRollingBody(int days) {
    return 'The last $days days at a glance.';
  }

  @override
  String get remindersNotifRollingTitle => 'Rolling review';

  @override
  String remindersNotifStartsIn(int minutes, String time) {
    return 'Starts in $minutes minutes ($time)';
  }

  @override
  String remindersNotifStartsNow(String time) {
    return 'Starts now ($time)';
  }

  @override
  String get remindersNotifWeeklyBody =>
      'Look back at the week and plan the next one.';

  @override
  String get remindersNotifWeeklyTitle => 'Weekly review';

  @override
  String get remindersNotifWrapUpBody =>
      'A few minutes to close the day, if you like.';

  @override
  String get remindersNotificationsOff => 'Notifications are off';

  @override
  String get remindersNotificationsOffHelp =>
      'Reminders will not show. If Allow does not open a prompt, turn them on in the system settings: Apps > LifeOS > Notifications.';

  @override
  String get remindersOff => 'Off';

  @override
  String get remindersQuietEnds => 'Ends';

  @override
  String get remindersQuietNote => 'No reminders are shown in this time.';

  @override
  String get remindersQuietStarts => 'Starts';

  @override
  String remindersRollingReviewTitle(int days) {
    return 'Rolling review (every $days days)';
  }

  @override
  String get remindersSectionPrivacy => 'Privacy';

  @override
  String get remindersSectionQuietHours => 'Quiet hours';

  @override
  String get remindersSectionReviews => 'Reviews';

  @override
  String get remindersStatusUnknown => 'Notification status is unknown';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersWeeklyReviewTitle => 'Weekly review (Sundays)';

  @override
  String get remindersWrapUpTitle => 'Daily wrap-up';

  @override
  String get captureActionsTooltip => 'Capture actions';

  @override
  String get captureConvertToTask => 'Convert to task';

  @override
  String get captureDeleteMessage => 'This cannot be undone.';

  @override
  String get captureDeleteTitle => 'Delete capture?';

  @override
  String get captureFabLabel => 'Capture';

  @override
  String get captureHint => 'A task, an idea, something to remember...';

  @override
  String captureInboxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in Inbox',
      one: '1 in Inbox',
    );
    return '$_temp0';
  }

  @override
  String get captureInboxEmptyMessage =>
      'Captured items wait here until you process them.';

  @override
  String get captureInboxEmptyTitle => 'Inbox is empty';

  @override
  String get captureInboxTitle => 'Inbox';

  @override
  String get captureKeepAsNote => 'Keep as note';

  @override
  String get captureMoveToInbox => 'Move to Inbox';

  @override
  String get captureNotesEmptyMessage =>
      'Captures you keep as notes appear here.';

  @override
  String get captureNotesEmptyTitle => 'No notes';

  @override
  String get captureNotesTitle => 'Notes';

  @override
  String get captureQuickTitle => 'Quick capture';

  @override
  String get captureSavedToInbox => 'Saved to Inbox';

  @override
  String get captureTaskCreated => 'Task created';

  @override
  String reviewCompletion(int completed, int scheduled) {
    return '$completed of $scheduled completed';
  }

  @override
  String reviewCompletionSkipped(int completed, int scheduled, int skipped) {
    return '$completed of $scheduled completed, $skipped skipped';
  }

  @override
  String get reviewDailyWrapUpSubtitle => 'Close today in a few minutes';

  @override
  String get reviewDailyWrapUpTitle => 'Daily wrap-up';

  @override
  String get reviewDoneTodayTitle => 'Done today';

  @override
  String reviewDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get reviewDueToday => 'Due today';

  @override
  String get reviewEarlierEmpty => 'Nothing is waiting from earlier days.';

  @override
  String get reviewEarlierSubtitle => 'Open tasks whose due date has passed.';

  @override
  String get reviewEarlierTitle => 'From earlier days';

  @override
  String get reviewHabitCompletionSemantics => 'Habit completion this week';

  @override
  String get reviewHabitNotScheduled => 'Not scheduled in these days.';

  @override
  String reviewHabitProgress(int completed, int scheduled) {
    return 'Done $completed of $scheduled planned days.';
  }

  @override
  String reviewHabitProgressSkipped(int completed, int scheduled, int skipped) {
    return 'Done $completed of $scheduled planned days, skipped $skipped.';
  }

  @override
  String get reviewHabitsTitle => 'Habits';

  @override
  String get reviewInboxEmpty => 'Nothing waiting in the Inbox.';

  @override
  String reviewInboxWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count captures are waiting.',
      one: '1 capture is waiting.',
    );
    return '$_temp0';
  }

  @override
  String get reviewMovedToTomorrow => 'Moved to tomorrow';

  @override
  String get reviewNoActiveHabits => 'No active habits.';

  @override
  String get reviewNoHabitsThisWeek => 'No habits scheduled this week.';

  @override
  String get reviewNoOpenTasksToPick => 'No open tasks to pick from.';

  @override
  String get reviewNoTasksCompleted => 'No tasks completed this week.';

  @override
  String get reviewNotesLabel => 'How did the week go?';

  @override
  String get reviewNotesSave => 'Save notes';

  @override
  String get reviewNotesSaved => 'Notes saved.';

  @override
  String get reviewNotesTitle => 'Notes';

  @override
  String get reviewNothingDoneToday =>
      'Nothing marked done today. That is fine.';

  @override
  String get reviewNothingOpenToday => 'Nothing due today is left open.';

  @override
  String reviewOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open tasks.',
      one: '1 open task.',
    );
    return '$_temp0';
  }

  @override
  String get reviewOpenInbox => 'Open Inbox';

  @override
  String reviewPickLimit(int max) {
    return 'Pick up to $max priorities.';
  }

  @override
  String get reviewReschedule => 'Reschedule';

  @override
  String get reviewRescheduled => 'Rescheduled';

  @override
  String get reviewRollingDoneTitle => 'Done';

  @override
  String get reviewRollingNothingDone => 'No tasks marked done in these days.';

  @override
  String reviewRollingPeriod(int days, String start, String end) {
    return 'Last $days days: $start to $end';
  }

  @override
  String get reviewRollingSubtitle => 'The last few days at a glance';

  @override
  String get reviewRollingTitle => 'Rolling review';

  @override
  String get reviewStillOpenTitle => 'Still open';

  @override
  String reviewTasksCompletedCount(int count) {
    return 'Tasks completed: $count';
  }

  @override
  String get reviewTasksCompletedTitle => 'Tasks completed';

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewTodayPriorities => 'Today\'s priorities';

  @override
  String get reviewTomorrowButton => 'Tomorrow';

  @override
  String reviewTomorrowPrioritiesSubtitle(int max) {
    return 'Pick up to $max. They show first on Today.';
  }

  @override
  String get reviewTomorrowPrioritiesTitle => 'Tomorrow\'s priorities';

  @override
  String get reviewViewAllTasks => 'View all tasks';

  @override
  String get reviewWrapUpIntro =>
      'A few minutes to close the day. Skip anything you like.';

  @override
  String get reviewWrapUpNoteHint => 'Optional';

  @override
  String get reviewWrapUpNoteTitle => 'A note about today';

  @override
  String scheduleDayHeadingToday(String day) {
    return '$day (today)';
  }

  @override
  String get scheduleEditEvent => 'Edit event';

  @override
  String get scheduleEmptyWeekMessage => 'Tap \"New event\" to add one.';

  @override
  String get scheduleEmptyWeekTitle => 'No events this week';

  @override
  String scheduleEnds(String time) {
    return 'Ends $time';
  }

  @override
  String get scheduleEventNotFound => 'Event not found';

  @override
  String get scheduleEventRemovedMessage =>
      'This event was removed from your schedule.';

  @override
  String get scheduleFieldDescription => 'Description';

  @override
  String get scheduleFieldTitle => 'Title';

  @override
  String get scheduleKindOneTime => 'One-time';

  @override
  String get scheduleKindWeekly => 'Weekly';

  @override
  String get scheduleNewEvent => 'New event';

  @override
  String get scheduleNoEventsDay => 'No events';

  @override
  String get scheduleNoEventsToday => 'No events today.';

  @override
  String get scheduleOneTimeEventLabel => 'One-time event';

  @override
  String get scheduleReminder => 'Reminder';

  @override
  String get scheduleReminderAtStart => 'At the start';

  @override
  String scheduleReminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String get scheduleReminderOff => 'Off';

  @override
  String get scheduleRemove => 'Remove';

  @override
  String get scheduleRemoveEventBody =>
      'It will no longer appear in your schedule.';

  @override
  String get scheduleRemoveEventTitle => 'Remove event?';

  @override
  String get scheduleRepeatsEvery => 'Repeats every';

  @override
  String scheduleStarts(String time) {
    return 'Starts $time';
  }

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleTodaySectionTitle => 'Today\'s schedule';

  @override
  String get scheduleViewSchedule => 'View Schedule';

  @override
  String get scheduleWeeklyEventLabel => 'Weekly event';

  @override
  String get todayInboxTooltip => 'Inbox';

  @override
  String todayNextTitle(String title) {
    return 'Next: $title';
  }

  @override
  String get todayNothingElse => 'Nothing else on the schedule today';

  @override
  String get todayNothingPlanned => 'Nothing planned for today.';

  @override
  String todayNowTitle(String title) {
    return 'Now: $title';
  }

  @override
  String todayProgressCount(int completed, int total) {
    return '$completed of $total done today';
  }

  @override
  String get todayProgressSemantics => 'Progress today';

  @override
  String todayProgressUnavailable(String message) {
    return 'Progress is unavailable. $message';
  }

  @override
  String get todayRestOfDay => 'The rest of the day is yours.';

  @override
  String get todaySettingsTooltip => 'Settings';

  @override
  String get todayTitle => 'Today';

  @override
  String get tasksActionArchive => 'Archive';

  @override
  String get tasksActionMarkDone => 'Mark as Done';

  @override
  String get tasksActionMarkInProgress => 'Mark as In progress';

  @override
  String get tasksActionMarkTodo => 'Mark as To do';

  @override
  String get tasksActionRestore => 'Restore';

  @override
  String get tasksActionsTooltip => 'Task actions';

  @override
  String get tasksArchivedMessage =>
      'This task is archived. Restore it to edit.';

  @override
  String get tasksArchivedTask => 'Archived task';

  @override
  String tasksCheckboxMarkDone(String title) {
    return 'Mark $title as done';
  }

  @override
  String tasksCheckboxMarkTodo(String title) {
    return 'Mark $title as to do';
  }

  @override
  String get tasksClearDueDate => 'Clear due date';

  @override
  String tasksDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get tasksEditTask => 'Edit task';

  @override
  String tasksEmptyFiltered(String filter) {
    return 'No $filter tasks';
  }

  @override
  String get tasksEmptyMessage => 'Tap \"New task\" to add one.';

  @override
  String get tasksEmptyTitle => 'No tasks yet';

  @override
  String get tasksFieldArea => 'Area';

  @override
  String get tasksFieldAreaHelper => 'Pick one below or type your own.';

  @override
  String get tasksFieldDescription => 'Description';

  @override
  String get tasksFieldDueDate => 'Due date';

  @override
  String get tasksFieldPriority => 'Priority';

  @override
  String get tasksFieldTitle => 'Title';

  @override
  String get tasksFilterActive => 'Active';

  @override
  String get tasksNewTask => 'New task';

  @override
  String get tasksNoDueDate => 'No due date';

  @override
  String get tasksNotFoundTitle => 'Task not found';

  @override
  String get tasksOverdueNoticeSubtitle =>
      'Pick them up or move them when it suits you.';

  @override
  String tasksOverdueNoticeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks from earlier days are still open',
      one: '1 task from earlier days is still open',
    );
    return '$_temp0';
  }

  @override
  String tasksOverdueOn(String date) {
    return 'Overdue $date';
  }

  @override
  String get tasksPriorityHigh => 'High';

  @override
  String tasksPriorityLabel(String priority) {
    return '$priority priority';
  }

  @override
  String get tasksPriorityLow => 'Low';

  @override
  String get tasksPriorityMedium => 'Medium';

  @override
  String get tasksQuickCaptureTooltip => 'Quick capture';

  @override
  String get tasksStatusArchived => 'Archived';

  @override
  String get tasksStatusDone => 'Done';

  @override
  String get tasksStatusInProgress => 'In progress';

  @override
  String get tasksStatusTodo => 'To do';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tasksTodayEmpty => 'No tasks due today.';

  @override
  String get tasksTodayTitle => 'Today\'s tasks';

  @override
  String get tasksViewAll => 'View All Tasks';
}
