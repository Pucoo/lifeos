import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'LifeOS'**
  String get appName;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get commonSomethingWentWrong;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @backupExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of all your data to a file.'**
  String get backupExportSubtitle;

  /// No description provided for @backupExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExportTitle;

  /// No description provided for @backupPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Backups stay where you save them. LifeOS does not upload them anywhere. Keep a recent copy outside the phone.'**
  String get backupPrivacyNote;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestoreDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your current data will be replaced by the backup. A copy of the current data is kept on the device first.'**
  String get backupRestoreDialogBody;

  /// No description provided for @backupRestoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get backupRestoreDialogTitle;

  /// No description provided for @backupRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your data with a backup file.'**
  String get backupRestoreSubtitle;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String settingsDaysCount(int count);

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @settingsRemindersTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review reminders, quiet hours, privacy'**
  String get settingsRemindersTileSubtitle;

  /// No description provided for @settingsRemindersTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders and quiet hours'**
  String get settingsRemindersTileTitle;

  /// No description provided for @settingsReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get settingsReviews;

  /// No description provided for @settingsRollingReviewCovers.
  ///
  /// In en, this message translates to:
  /// **'Rolling review covers'**
  String get settingsRollingReviewCovers;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sharedNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get sharedNextWeek;

  /// No description provided for @sharedPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get sharedPreviousWeek;

  /// No description provided for @sharedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get sharedThisWeek;

  /// No description provided for @sharedUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get sharedUnexpectedError;

  /// No description provided for @shellTabHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get shellTabHabits;

  /// No description provided for @shellTabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get shellTabReview;

  /// No description provided for @shellTabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get shellTabSchedule;

  /// No description provided for @shellTabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get shellTabToday;

  /// No description provided for @failureBackupCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the backup.'**
  String get failureBackupCreateFailed;

  /// No description provided for @failureBackupDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged.'**
  String get failureBackupDamaged;

  /// No description provided for @failureBackupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version of LifeOS. Update the app first.'**
  String get failureBackupNewerVersion;

  /// No description provided for @failureBackupNotLifeOs.
  ///
  /// In en, this message translates to:
  /// **'This file is not a LifeOS backup.'**
  String get failureBackupNotLifeOs;

  /// No description provided for @failureBackupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the backup. Your previous data is kept in {fileName}.'**
  String failureBackupRestoreFailed(String fileName);

  /// No description provided for @failureCaptureContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Write something to capture.'**
  String get failureCaptureContentRequired;

  /// No description provided for @failureCaptureContentTooLong.
  ///
  /// In en, this message translates to:
  /// **'A capture can be at most {max} characters.'**
  String failureCaptureContentTooLong(int max);

  /// No description provided for @failureCaptureDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the capture.'**
  String get failureCaptureDeleteFailed;

  /// No description provided for @failureCaptureDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'A capture with this id already exists.'**
  String get failureCaptureDuplicateId;

  /// No description provided for @failureCaptureInboxLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the inbox.'**
  String get failureCaptureInboxLoadFailed;

  /// No description provided for @failureCaptureLoadOneFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the capture.'**
  String get failureCaptureLoadOneFailed;

  /// No description provided for @failureCaptureNotFound.
  ///
  /// In en, this message translates to:
  /// **'This capture no longer exists.'**
  String get failureCaptureNotFound;

  /// No description provided for @failureCaptureSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the capture.'**
  String get failureCaptureSaveFailed;

  /// No description provided for @failureCaptureStoredInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved capture is not valid.'**
  String get failureCaptureStoredInvalid;

  /// No description provided for @failureCaptureUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the capture.'**
  String get failureCaptureUpdateFailed;

  /// No description provided for @failureDatabaseDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This record already exists.'**
  String get failureDatabaseDuplicate;

  /// No description provided for @failureHabitBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'That day is before the habit was created.'**
  String get failureHabitBeforeStart;

  /// No description provided for @failureHabitDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'A habit with this id already exists.'**
  String get failureHabitDuplicateId;

  /// No description provided for @failureHabitFutureDate.
  ///
  /// In en, this message translates to:
  /// **'You can only log today or earlier.'**
  String get failureHabitFutureDate;

  /// No description provided for @failureHabitLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load habits.'**
  String get failureHabitLoadFailed;

  /// No description provided for @failureHabitLoadOneFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the habit.'**
  String get failureHabitLoadOneFailed;

  /// No description provided for @failureHabitLogClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not clear the habit log.'**
  String get failureHabitLogClearFailed;

  /// No description provided for @failureHabitLogSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the habit log.'**
  String get failureHabitLogSaveFailed;

  /// No description provided for @failureHabitLogsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load habit logs.'**
  String get failureHabitLogsLoadFailed;

  /// No description provided for @failureHabitNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get failureHabitNameRequired;

  /// No description provided for @failureHabitNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be at most {max} characters.'**
  String failureHabitNameTooLong(int max);

  /// No description provided for @failureHabitNotFound.
  ///
  /// In en, this message translates to:
  /// **'This habit no longer exists.'**
  String get failureHabitNotFound;

  /// No description provided for @failureHabitNotScheduled.
  ///
  /// In en, this message translates to:
  /// **'This habit is not scheduled on that day.'**
  String get failureHabitNotScheduled;

  /// No description provided for @failureHabitRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the habit.'**
  String get failureHabitRemoveFailed;

  /// No description provided for @failureHabitRemoved.
  ///
  /// In en, this message translates to:
  /// **'This habit was removed.'**
  String get failureHabitRemoved;

  /// No description provided for @failureHabitRemovedNotEditable.
  ///
  /// In en, this message translates to:
  /// **'This habit was removed and cannot be edited.'**
  String get failureHabitRemovedNotEditable;

  /// No description provided for @failureHabitSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the habit.'**
  String get failureHabitSaveFailed;

  /// No description provided for @failureHabitStoredLogDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved habit log has an invalid date.'**
  String get failureHabitStoredLogDateInvalid;

  /// No description provided for @failureHabitStoredLogStatusInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved habit log has an unknown status.'**
  String get failureHabitStoredLogStatusInvalid;

  /// No description provided for @failureHabitStoredWeekdayInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved habit has an invalid weekday.'**
  String get failureHabitStoredWeekdayInvalid;

  /// No description provided for @failureHabitWeekdaysInvalid.
  ///
  /// In en, this message translates to:
  /// **'Days of the week must be Monday to Sunday.'**
  String get failureHabitWeekdaysInvalid;

  /// No description provided for @failureHabitWeekdaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day of the week.'**
  String get failureHabitWeekdaysRequired;

  /// No description provided for @failureReviewDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'A review with this id already exists.'**
  String get failureReviewDuplicateId;

  /// No description provided for @failureReviewNoteLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the note.'**
  String get failureReviewNoteLoadFailed;

  /// No description provided for @failureReviewNoteSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the note.'**
  String get failureReviewNoteSaveFailed;

  /// No description provided for @failureReviewPrioritiesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the priorities.'**
  String get failureReviewPrioritiesLoadFailed;

  /// No description provided for @failureReviewPrioritiesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the priorities.'**
  String get failureReviewPrioritiesSaveFailed;

  /// No description provided for @failureReviewPriorityPickedTwice.
  ///
  /// In en, this message translates to:
  /// **'A task can be picked only once.'**
  String get failureReviewPriorityPickedTwice;

  /// No description provided for @failureReviewStoredNoteDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved daily note has an invalid date.'**
  String get failureReviewStoredNoteDateInvalid;

  /// No description provided for @failureReviewStoredWeekDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved weekly review has an invalid date.'**
  String get failureReviewStoredWeekDateInvalid;

  /// No description provided for @failureReviewTooManyPriorities.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {max} priorities.'**
  String failureReviewTooManyPriorities(int max);

  /// No description provided for @failureReviewWeeklyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the weekly review.'**
  String get failureReviewWeeklyLoadFailed;

  /// No description provided for @failureReviewWeeklySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the notes.'**
  String get failureReviewWeeklySaveFailed;

  /// No description provided for @failureScheduleDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a date.'**
  String get failureScheduleDateRequired;

  /// No description provided for @failureScheduleDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'An event with this id already exists.'**
  String get failureScheduleDuplicateId;

  /// No description provided for @failureScheduleEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be later than start time.'**
  String get failureScheduleEndBeforeStart;

  /// No description provided for @failureScheduleEndTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'End time must be a time of day.'**
  String get failureScheduleEndTimeInvalid;

  /// No description provided for @failureScheduleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the schedule.'**
  String get failureScheduleLoadFailed;

  /// No description provided for @failureScheduleLoadOneFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the event.'**
  String get failureScheduleLoadOneFailed;

  /// No description provided for @failureScheduleNotFound.
  ///
  /// In en, this message translates to:
  /// **'This event no longer exists.'**
  String get failureScheduleNotFound;

  /// No description provided for @failureScheduleOneTimeWithWeekday.
  ///
  /// In en, this message translates to:
  /// **'A one-time event cannot also have a weekday.'**
  String get failureScheduleOneTimeWithWeekday;

  /// No description provided for @failureScheduleReminderOffsetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Remind at the start or 5, 10 or 15 minutes before.'**
  String get failureScheduleReminderOffsetInvalid;

  /// No description provided for @failureScheduleRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the event.'**
  String get failureScheduleRemoveFailed;

  /// No description provided for @failureScheduleRemovedNotEditable.
  ///
  /// In en, this message translates to:
  /// **'This event was removed and cannot be edited.'**
  String get failureScheduleRemovedNotEditable;

  /// No description provided for @failureScheduleSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the event.'**
  String get failureScheduleSaveFailed;

  /// No description provided for @failureScheduleStartTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Start time must be a time of day.'**
  String get failureScheduleStartTimeInvalid;

  /// No description provided for @failureScheduleStoredEntryInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved event is not valid.'**
  String get failureScheduleStoredEntryInvalid;

  /// No description provided for @failureScheduleTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required.'**
  String get failureScheduleTitleRequired;

  /// No description provided for @failureScheduleTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be at most {max} characters.'**
  String failureScheduleTitleTooLong(int max);

  /// No description provided for @failureScheduleWeekdayRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a day of the week.'**
  String get failureScheduleWeekdayRequired;

  /// No description provided for @failureScheduleWeeklyWithDate.
  ///
  /// In en, this message translates to:
  /// **'A weekly event cannot also have a date.'**
  String get failureScheduleWeeklyWithDate;

  /// No description provided for @failureSettingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the settings.'**
  String get failureSettingsLoadFailed;

  /// No description provided for @failureSettingsRollingReviewDaysOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'The rolling review covers {min} to {max} days.'**
  String failureSettingsRollingReviewDaysOutOfRange(int min, int max);

  /// No description provided for @failureSettingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the settings.'**
  String get failureSettingsSaveFailed;

  /// No description provided for @failureSettingsTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Times must be a time of day.'**
  String get failureSettingsTimeInvalid;

  /// No description provided for @failureTaskAlreadyInStatus.
  ///
  /// In en, this message translates to:
  /// **'This task is already {status, select, todo{To do} inProgress{In progress} done{Done} archived{Archived} other{{status}}}.'**
  String failureTaskAlreadyInStatus(String status);

  /// No description provided for @failureTaskArchivedNotEditable.
  ///
  /// In en, this message translates to:
  /// **'Archived tasks cannot be edited. Restore the task first.'**
  String get failureTaskArchivedNotEditable;

  /// No description provided for @failureTaskAreaTooLong.
  ///
  /// In en, this message translates to:
  /// **'Area must be at most {max} characters.'**
  String failureTaskAreaTooLong(int max);

  /// No description provided for @failureTaskAreasLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load areas.'**
  String get failureTaskAreasLoadFailed;

  /// No description provided for @failureTaskChangedMeanwhile.
  ///
  /// In en, this message translates to:
  /// **'This task was changed in the meantime. Please try again.'**
  String get failureTaskChangedMeanwhile;

  /// No description provided for @failureTaskDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'A task with this id already exists.'**
  String get failureTaskDuplicateId;

  /// No description provided for @failureTaskLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks.'**
  String get failureTaskLoadFailed;

  /// No description provided for @failureTaskLoadOneFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the task.'**
  String get failureTaskLoadOneFailed;

  /// No description provided for @failureTaskNotFound.
  ///
  /// In en, this message translates to:
  /// **'This task no longer exists.'**
  String get failureTaskNotFound;

  /// No description provided for @failureTaskOnlyArchivedRestorable.
  ///
  /// In en, this message translates to:
  /// **'Only archived tasks can be restored.'**
  String get failureTaskOnlyArchivedRestorable;

  /// No description provided for @failureTaskOnlyOpenReschedulable.
  ///
  /// In en, this message translates to:
  /// **'Only open tasks can be rescheduled.'**
  String get failureTaskOnlyOpenReschedulable;

  /// No description provided for @failureTaskSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the task.'**
  String get failureTaskSaveFailed;

  /// No description provided for @failureTaskStatusChangeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'A task cannot move from {from, select, todo{To do} inProgress{In progress} done{Done} archived{Archived} other{{from}}} to {to, select, todo{To do} inProgress{In progress} done{Done} archived{Archived} other{{to}}}.'**
  String failureTaskStatusChangeNotAllowed(String from, String to);

  /// No description provided for @failureTaskStatusUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the task status.'**
  String get failureTaskStatusUpdateFailed;

  /// No description provided for @failureTaskStoredPriorityInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved task has an unknown priority.'**
  String get failureTaskStoredPriorityInvalid;

  /// No description provided for @failureTaskStoredStatusInvalid.
  ///
  /// In en, this message translates to:
  /// **'A saved task has an unknown status.'**
  String get failureTaskStoredStatusInvalid;

  /// No description provided for @failureTaskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required.'**
  String get failureTaskTitleRequired;

  /// No description provided for @failureTaskTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be at most {max} characters.'**
  String failureTaskTitleTooLong(int max);

  /// No description provided for @habitsActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Habit actions'**
  String get habitsActionsTooltip;

  /// No description provided for @habitsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get habitsClear;

  /// No description provided for @habitsClearForTodaySemantic.
  ///
  /// In en, this message translates to:
  /// **'Clear {name} for today'**
  String habitsClearForTodaySemantic(String name);

  /// No description provided for @habitsClearTodayLog.
  ///
  /// In en, this message translates to:
  /// **'Clear today\'s log'**
  String get habitsClearTodayLog;

  /// No description provided for @habitsCompletion.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {scheduled} completed'**
  String habitsCompletion(int completed, int scheduled);

  /// No description provided for @habitsCompletionWithSkipped.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {scheduled} completed, {skipped} skipped'**
  String habitsCompletionWithSkipped(int completed, int scheduled, int skipped);

  /// No description provided for @habitsDetailFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get habitsDetailFallbackTitle;

  /// No description provided for @habitsEditHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitsEditHabit;

  /// No description provided for @habitsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New habit\" to add one.'**
  String get habitsEmptyMessage;

  /// No description provided for @habitsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get habitsEmptyTitle;

  /// No description provided for @habitsEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitsEveryDay;

  /// No description provided for @habitsFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get habitsFieldDescription;

  /// No description provided for @habitsFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get habitsFieldName;

  /// No description provided for @habitsLogActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Log actions'**
  String get habitsLogActionsTooltip;

  /// No description provided for @habitsMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get habitsMarkCompleted;

  /// No description provided for @habitsMarkCompletedTodaySemantic.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as completed today'**
  String habitsMarkCompletedTodaySemantic(String name);

  /// No description provided for @habitsMarkSkipped.
  ///
  /// In en, this message translates to:
  /// **'Mark as skipped'**
  String get habitsMarkSkipped;

  /// No description provided for @habitsNewHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get habitsNewHabit;

  /// No description provided for @habitsNoScheduledDaysYet.
  ///
  /// In en, this message translates to:
  /// **'No scheduled days yet this week'**
  String get habitsNoScheduledDaysYet;

  /// No description provided for @habitsNoneScheduledToday.
  ///
  /// In en, this message translates to:
  /// **'No habits scheduled today.'**
  String get habitsNoneScheduledToday;

  /// No description provided for @habitsNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It was removed or does not exist.'**
  String get habitsNotFoundMessage;

  /// No description provided for @habitsNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit not found'**
  String get habitsNotFoundTitle;

  /// No description provided for @habitsNotScheduledTodaySemantic.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled today'**
  String get habitsNotScheduledTodaySemantic;

  /// No description provided for @habitsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get habitsRemove;

  /// No description provided for @habitsRemoveDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'It will no longer appear in your habits. Its history is kept.'**
  String get habitsRemoveDialogMessage;

  /// No description provided for @habitsRemoveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove habit?'**
  String get habitsRemoveDialogTitle;

  /// No description provided for @habitsRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'This habit was removed.'**
  String get habitsRemovedMessage;

  /// No description provided for @habitsRepeatsOn.
  ///
  /// In en, this message translates to:
  /// **'Repeats on'**
  String get habitsRepeatsOn;

  /// No description provided for @habitsSkipToday.
  ///
  /// In en, this message translates to:
  /// **'Skip today'**
  String get habitsSkipToday;

  /// No description provided for @habitsSkippedToday.
  ///
  /// In en, this message translates to:
  /// **'Skipped today'**
  String get habitsSkippedToday;

  /// No description provided for @habitsStatusBeforeCreated.
  ///
  /// In en, this message translates to:
  /// **'Before the habit was created'**
  String get habitsStatusBeforeCreated;

  /// No description provided for @habitsStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get habitsStatusCompleted;

  /// No description provided for @habitsStatusNotLogged.
  ///
  /// In en, this message translates to:
  /// **'Not logged'**
  String get habitsStatusNotLogged;

  /// No description provided for @habitsStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get habitsStatusSkipped;

  /// No description provided for @habitsStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get habitsStatusUpcoming;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTitle;

  /// No description provided for @habitsTodaySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s habits'**
  String get habitsTodaySectionTitle;

  /// No description provided for @habitsViewHabits.
  ///
  /// In en, this message translates to:
  /// **'View Habits'**
  String get habitsViewHabits;

  /// No description provided for @habitsWeeklyCompletionSemantic.
  ///
  /// In en, this message translates to:
  /// **'Weekly completion'**
  String get habitsWeeklyCompletionSemantic;

  /// No description provided for @remindersActionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get remindersActionSkip;

  /// No description provided for @remindersActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get remindersActionSnooze;

  /// No description provided for @remindersAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get remindersAllow;

  /// No description provided for @remindersAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed'**
  String get remindersAllowed;

  /// No description provided for @remindersChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Schedule and review reminders you turned on.'**
  String get remindersChannelDescription;

  /// No description provided for @remindersChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersChannelName;

  /// No description provided for @remindersChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking notifications...'**
  String get remindersChecking;

  /// No description provided for @remindersEventNote.
  ///
  /// In en, this message translates to:
  /// **'Event reminders are set on each event in the Schedule. Reminders may arrive a few minutes late to save battery.'**
  String get remindersEventNote;

  /// No description provided for @remindersHideNamesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show \"LifeOS reminder\" instead.'**
  String get remindersHideNamesSubtitle;

  /// No description provided for @remindersHideNamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide event names in notifications'**
  String get remindersHideNamesTitle;

  /// No description provided for @remindersNotifHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'LifeOS reminder'**
  String get remindersNotifHiddenTitle;

  /// No description provided for @remindersNotifRollingBody.
  ///
  /// In en, this message translates to:
  /// **'The last {days} days at a glance.'**
  String remindersNotifRollingBody(int days);

  /// No description provided for @remindersNotifRollingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rolling review'**
  String get remindersNotifRollingTitle;

  /// No description provided for @remindersNotifStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {minutes} minutes ({time})'**
  String remindersNotifStartsIn(int minutes, String time);

  /// No description provided for @remindersNotifStartsNow.
  ///
  /// In en, this message translates to:
  /// **'Starts now ({time})'**
  String remindersNotifStartsNow(String time);

  /// No description provided for @remindersNotifWeeklyBody.
  ///
  /// In en, this message translates to:
  /// **'Look back at the week and plan the next one.'**
  String get remindersNotifWeeklyBody;

  /// No description provided for @remindersNotifWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get remindersNotifWeeklyTitle;

  /// No description provided for @remindersNotifWrapUpBody.
  ///
  /// In en, this message translates to:
  /// **'A few minutes to close the day, if you like.'**
  String get remindersNotifWrapUpBody;

  /// No description provided for @remindersNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get remindersNotificationsOff;

  /// No description provided for @remindersNotificationsOffHelp.
  ///
  /// In en, this message translates to:
  /// **'Reminders will not show. If Allow does not open a prompt, turn them on in the system settings: Apps > LifeOS > Notifications.'**
  String get remindersNotificationsOffHelp;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get remindersOff;

  /// No description provided for @remindersQuietEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get remindersQuietEnds;

  /// No description provided for @remindersQuietNote.
  ///
  /// In en, this message translates to:
  /// **'No reminders are shown in this time.'**
  String get remindersQuietNote;

  /// No description provided for @remindersQuietStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get remindersQuietStarts;

  /// No description provided for @remindersRollingReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Rolling review (every {days} days)'**
  String remindersRollingReviewTitle(int days);

  /// No description provided for @remindersSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get remindersSectionPrivacy;

  /// No description provided for @remindersSectionQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get remindersSectionQuietHours;

  /// No description provided for @remindersSectionReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get remindersSectionReviews;

  /// No description provided for @remindersStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Notification status is unknown'**
  String get remindersStatusUnknown;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersWeeklyReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review (Sundays)'**
  String get remindersWeeklyReviewTitle;

  /// No description provided for @remindersWrapUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily wrap-up'**
  String get remindersWrapUpTitle;

  /// No description provided for @captureActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Capture actions'**
  String get captureActionsTooltip;

  /// No description provided for @captureConvertToTask.
  ///
  /// In en, this message translates to:
  /// **'Convert to task'**
  String get captureConvertToTask;

  /// No description provided for @captureDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get captureDeleteMessage;

  /// No description provided for @captureDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete capture?'**
  String get captureDeleteTitle;

  /// No description provided for @captureFabLabel.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get captureFabLabel;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'A task, an idea, something to remember...'**
  String get captureHint;

  /// No description provided for @captureInboxCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 in Inbox} other{{count} in Inbox}}'**
  String captureInboxCount(int count);

  /// No description provided for @captureInboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Captured items wait here until you process them.'**
  String get captureInboxEmptyMessage;

  /// No description provided for @captureInboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox is empty'**
  String get captureInboxEmptyTitle;

  /// No description provided for @captureInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get captureInboxTitle;

  /// No description provided for @captureKeepAsNote.
  ///
  /// In en, this message translates to:
  /// **'Keep as note'**
  String get captureKeepAsNote;

  /// No description provided for @captureMoveToInbox.
  ///
  /// In en, this message translates to:
  /// **'Move to Inbox'**
  String get captureMoveToInbox;

  /// No description provided for @captureNotesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Captures you keep as notes appear here.'**
  String get captureNotesEmptyMessage;

  /// No description provided for @captureNotesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get captureNotesEmptyTitle;

  /// No description provided for @captureNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get captureNotesTitle;

  /// No description provided for @captureQuickTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick capture'**
  String get captureQuickTitle;

  /// No description provided for @captureSavedToInbox.
  ///
  /// In en, this message translates to:
  /// **'Saved to Inbox'**
  String get captureSavedToInbox;

  /// No description provided for @captureTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created'**
  String get captureTaskCreated;

  /// No description provided for @reviewCompletion.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {scheduled} completed'**
  String reviewCompletion(int completed, int scheduled);

  /// No description provided for @reviewCompletionSkipped.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {scheduled} completed, {skipped} skipped'**
  String reviewCompletionSkipped(int completed, int scheduled, int skipped);

  /// No description provided for @reviewDailyWrapUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Close today in a few minutes'**
  String get reviewDailyWrapUpSubtitle;

  /// No description provided for @reviewDailyWrapUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily wrap-up'**
  String get reviewDailyWrapUpTitle;

  /// No description provided for @reviewDoneTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get reviewDoneTodayTitle;

  /// No description provided for @reviewDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String reviewDueOn(String date);

  /// No description provided for @reviewDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get reviewDueToday;

  /// No description provided for @reviewEarlierEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting from earlier days.'**
  String get reviewEarlierEmpty;

  /// No description provided for @reviewEarlierSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open tasks whose due date has passed.'**
  String get reviewEarlierSubtitle;

  /// No description provided for @reviewEarlierTitle.
  ///
  /// In en, this message translates to:
  /// **'From earlier days'**
  String get reviewEarlierTitle;

  /// No description provided for @reviewHabitCompletionSemantics.
  ///
  /// In en, this message translates to:
  /// **'Habit completion this week'**
  String get reviewHabitCompletionSemantics;

  /// No description provided for @reviewHabitNotScheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled in these days.'**
  String get reviewHabitNotScheduled;

  /// No description provided for @reviewHabitProgress.
  ///
  /// In en, this message translates to:
  /// **'Done {completed} of {scheduled} planned days.'**
  String reviewHabitProgress(int completed, int scheduled);

  /// No description provided for @reviewHabitProgressSkipped.
  ///
  /// In en, this message translates to:
  /// **'Done {completed} of {scheduled} planned days, skipped {skipped}.'**
  String reviewHabitProgressSkipped(int completed, int scheduled, int skipped);

  /// No description provided for @reviewHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get reviewHabitsTitle;

  /// No description provided for @reviewInboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting in the Inbox.'**
  String get reviewInboxEmpty;

  /// No description provided for @reviewInboxWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capture is waiting.} other{{count} captures are waiting.}}'**
  String reviewInboxWaiting(int count);

  /// No description provided for @reviewMovedToTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Moved to tomorrow'**
  String get reviewMovedToTomorrow;

  /// No description provided for @reviewNoActiveHabits.
  ///
  /// In en, this message translates to:
  /// **'No active habits.'**
  String get reviewNoActiveHabits;

  /// No description provided for @reviewNoHabitsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No habits scheduled this week.'**
  String get reviewNoHabitsThisWeek;

  /// No description provided for @reviewNoOpenTasksToPick.
  ///
  /// In en, this message translates to:
  /// **'No open tasks to pick from.'**
  String get reviewNoOpenTasksToPick;

  /// No description provided for @reviewNoTasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'No tasks completed this week.'**
  String get reviewNoTasksCompleted;

  /// No description provided for @reviewNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'How did the week go?'**
  String get reviewNotesLabel;

  /// No description provided for @reviewNotesSave.
  ///
  /// In en, this message translates to:
  /// **'Save notes'**
  String get reviewNotesSave;

  /// No description provided for @reviewNotesSaved.
  ///
  /// In en, this message translates to:
  /// **'Notes saved.'**
  String get reviewNotesSaved;

  /// No description provided for @reviewNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get reviewNotesTitle;

  /// No description provided for @reviewNothingDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing marked done today. That is fine.'**
  String get reviewNothingDoneToday;

  /// No description provided for @reviewNothingOpenToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today is left open.'**
  String get reviewNothingOpenToday;

  /// No description provided for @reviewOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open task.} other{{count} open tasks.}}'**
  String reviewOpenCount(int count);

  /// No description provided for @reviewOpenInbox.
  ///
  /// In en, this message translates to:
  /// **'Open Inbox'**
  String get reviewOpenInbox;

  /// No description provided for @reviewPickLimit.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {max} priorities.'**
  String reviewPickLimit(int max);

  /// No description provided for @reviewReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reviewReschedule;

  /// No description provided for @reviewRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled'**
  String get reviewRescheduled;

  /// No description provided for @reviewRollingDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewRollingDoneTitle;

  /// No description provided for @reviewRollingNothingDone.
  ///
  /// In en, this message translates to:
  /// **'No tasks marked done in these days.'**
  String get reviewRollingNothingDone;

  /// No description provided for @reviewRollingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Last {days} days: {start} to {end}'**
  String reviewRollingPeriod(int days, String start, String end);

  /// No description provided for @reviewRollingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The last few days at a glance'**
  String get reviewRollingSubtitle;

  /// No description provided for @reviewRollingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rolling review'**
  String get reviewRollingTitle;

  /// No description provided for @reviewStillOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get reviewStillOpenTitle;

  /// No description provided for @reviewTasksCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Tasks completed: {count}'**
  String reviewTasksCompletedCount(int count);

  /// No description provided for @reviewTasksCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks completed'**
  String get reviewTasksCompletedTitle;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @reviewTodayPriorities.
  ///
  /// In en, this message translates to:
  /// **'Today\'s priorities'**
  String get reviewTodayPriorities;

  /// No description provided for @reviewTomorrowButton.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get reviewTomorrowButton;

  /// No description provided for @reviewTomorrowPrioritiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {max}. They show first on Today.'**
  String reviewTomorrowPrioritiesSubtitle(int max);

  /// No description provided for @reviewTomorrowPrioritiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s priorities'**
  String get reviewTomorrowPrioritiesTitle;

  /// No description provided for @reviewViewAllTasks.
  ///
  /// In en, this message translates to:
  /// **'View all tasks'**
  String get reviewViewAllTasks;

  /// No description provided for @reviewWrapUpIntro.
  ///
  /// In en, this message translates to:
  /// **'A few minutes to close the day. Skip anything you like.'**
  String get reviewWrapUpIntro;

  /// No description provided for @reviewWrapUpNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get reviewWrapUpNoteHint;

  /// No description provided for @reviewWrapUpNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'A note about today'**
  String get reviewWrapUpNoteTitle;

  /// No description provided for @scheduleDayHeadingToday.
  ///
  /// In en, this message translates to:
  /// **'{day} (today)'**
  String scheduleDayHeadingToday(String day);

  /// No description provided for @scheduleEditEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get scheduleEditEvent;

  /// No description provided for @scheduleEmptyWeekMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New event\" to add one.'**
  String get scheduleEmptyWeekMessage;

  /// No description provided for @scheduleEmptyWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'No events this week'**
  String get scheduleEmptyWeekTitle;

  /// No description provided for @scheduleEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {time}'**
  String scheduleEnds(String time);

  /// No description provided for @scheduleEventNotFound.
  ///
  /// In en, this message translates to:
  /// **'Event not found'**
  String get scheduleEventNotFound;

  /// No description provided for @scheduleEventRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'This event was removed from your schedule.'**
  String get scheduleEventRemovedMessage;

  /// No description provided for @scheduleFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get scheduleFieldDescription;

  /// No description provided for @scheduleFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get scheduleFieldTitle;

  /// No description provided for @scheduleKindOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get scheduleKindOneTime;

  /// No description provided for @scheduleKindWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get scheduleKindWeekly;

  /// No description provided for @scheduleNewEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get scheduleNewEvent;

  /// No description provided for @scheduleNoEventsDay.
  ///
  /// In en, this message translates to:
  /// **'No events'**
  String get scheduleNoEventsDay;

  /// No description provided for @scheduleNoEventsToday.
  ///
  /// In en, this message translates to:
  /// **'No events today.'**
  String get scheduleNoEventsToday;

  /// No description provided for @scheduleOneTimeEventLabel.
  ///
  /// In en, this message translates to:
  /// **'One-time event'**
  String get scheduleOneTimeEventLabel;

  /// No description provided for @scheduleReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get scheduleReminder;

  /// No description provided for @scheduleReminderAtStart.
  ///
  /// In en, this message translates to:
  /// **'At the start'**
  String get scheduleReminderAtStart;

  /// No description provided for @scheduleReminderMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute before} other{{minutes} minutes before}}'**
  String scheduleReminderMinutesBefore(int minutes);

  /// No description provided for @scheduleReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get scheduleReminderOff;

  /// No description provided for @scheduleRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get scheduleRemove;

  /// No description provided for @scheduleRemoveEventBody.
  ///
  /// In en, this message translates to:
  /// **'It will no longer appear in your schedule.'**
  String get scheduleRemoveEventBody;

  /// No description provided for @scheduleRemoveEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove event?'**
  String get scheduleRemoveEventTitle;

  /// No description provided for @scheduleRepeatsEvery.
  ///
  /// In en, this message translates to:
  /// **'Repeats every'**
  String get scheduleRepeatsEvery;

  /// No description provided for @scheduleStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {time}'**
  String scheduleStarts(String time);

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleTodaySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get scheduleTodaySectionTitle;

  /// No description provided for @scheduleViewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View Schedule'**
  String get scheduleViewSchedule;

  /// No description provided for @scheduleWeeklyEventLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly event'**
  String get scheduleWeeklyEventLabel;

  /// No description provided for @todayInboxTooltip.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get todayInboxTooltip;

  /// No description provided for @todayNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String todayNextTitle(String title);

  /// No description provided for @todayNothingElse.
  ///
  /// In en, this message translates to:
  /// **'Nothing else on the schedule today'**
  String get todayNothingElse;

  /// No description provided for @todayNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today.'**
  String get todayNothingPlanned;

  /// No description provided for @todayNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Now: {title}'**
  String todayNowTitle(String title);

  /// No description provided for @todayProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} done today'**
  String todayProgressCount(int completed, int total);

  /// No description provided for @todayProgressSemantics.
  ///
  /// In en, this message translates to:
  /// **'Progress today'**
  String get todayProgressSemantics;

  /// No description provided for @todayProgressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Progress is unavailable. {message}'**
  String todayProgressUnavailable(String message);

  /// No description provided for @todayRestOfDay.
  ///
  /// In en, this message translates to:
  /// **'The rest of the day is yours.'**
  String get todayRestOfDay;

  /// No description provided for @todaySettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get todaySettingsTooltip;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @tasksActionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get tasksActionArchive;

  /// No description provided for @tasksActionMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as Done'**
  String get tasksActionMarkDone;

  /// No description provided for @tasksActionMarkInProgress.
  ///
  /// In en, this message translates to:
  /// **'Mark as In progress'**
  String get tasksActionMarkInProgress;

  /// No description provided for @tasksActionMarkTodo.
  ///
  /// In en, this message translates to:
  /// **'Mark as To do'**
  String get tasksActionMarkTodo;

  /// No description provided for @tasksActionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get tasksActionRestore;

  /// No description provided for @tasksActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Task actions'**
  String get tasksActionsTooltip;

  /// No description provided for @tasksArchivedMessage.
  ///
  /// In en, this message translates to:
  /// **'This task is archived. Restore it to edit.'**
  String get tasksArchivedMessage;

  /// No description provided for @tasksArchivedTask.
  ///
  /// In en, this message translates to:
  /// **'Archived task'**
  String get tasksArchivedTask;

  /// No description provided for @tasksCheckboxMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as done'**
  String tasksCheckboxMarkDone(String title);

  /// No description provided for @tasksCheckboxMarkTodo.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as to do'**
  String tasksCheckboxMarkTodo(String title);

  /// No description provided for @tasksClearDueDate.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get tasksClearDueDate;

  /// No description provided for @tasksDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String tasksDueOn(String date);

  /// No description provided for @tasksEditTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get tasksEditTask;

  /// No description provided for @tasksEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No {filter} tasks'**
  String tasksEmptyFiltered(String filter);

  /// No description provided for @tasksEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New task\" to add one.'**
  String get tasksEmptyMessage;

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksFieldArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get tasksFieldArea;

  /// No description provided for @tasksFieldAreaHelper.
  ///
  /// In en, this message translates to:
  /// **'Pick one below or type your own.'**
  String get tasksFieldAreaHelper;

  /// No description provided for @tasksFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tasksFieldDescription;

  /// No description provided for @tasksFieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tasksFieldDueDate;

  /// No description provided for @tasksFieldPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tasksFieldPriority;

  /// No description provided for @tasksFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tasksFieldTitle;

  /// No description provided for @tasksFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tasksFilterActive;

  /// No description provided for @tasksNewTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get tasksNewTask;

  /// No description provided for @tasksNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get tasksNoDueDate;

  /// No description provided for @tasksNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get tasksNotFoundTitle;

  /// No description provided for @tasksOverdueNoticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick them up or move them when it suits you.'**
  String get tasksOverdueNoticeSubtitle;

  /// No description provided for @tasksOverdueNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task from earlier days is still open} other{{count} tasks from earlier days are still open}}'**
  String tasksOverdueNoticeTitle(int count);

  /// No description provided for @tasksOverdueOn.
  ///
  /// In en, this message translates to:
  /// **'Overdue {date}'**
  String tasksOverdueOn(String date);

  /// No description provided for @tasksPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get tasksPriorityHigh;

  /// No description provided for @tasksPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'{priority} priority'**
  String tasksPriorityLabel(String priority);

  /// No description provided for @tasksPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tasksPriorityLow;

  /// No description provided for @tasksPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tasksPriorityMedium;

  /// No description provided for @tasksQuickCaptureTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick capture'**
  String get tasksQuickCaptureTooltip;

  /// No description provided for @tasksStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get tasksStatusArchived;

  /// No description provided for @tasksStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksStatusDone;

  /// No description provided for @tasksStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get tasksStatusInProgress;

  /// No description provided for @tasksStatusTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get tasksStatusTodo;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @tasksTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks due today.'**
  String get tasksTodayEmpty;

  /// No description provided for @tasksTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get tasksTodayTitle;

  /// No description provided for @tasksViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All Tasks'**
  String get tasksViewAll;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
