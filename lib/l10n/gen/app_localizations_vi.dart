// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'LifeOS';

  @override
  String get commonAdd => 'Thêm';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonClose => 'Đóng';

  @override
  String get commonDelete => 'Xóa';

  @override
  String get commonDone => 'Xong';

  @override
  String get commonEdit => 'Sửa';

  @override
  String get commonLoading => 'Đang tải…';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonSomethingWentWrong => 'Đã xảy ra lỗi.';

  @override
  String get commonUndo => 'Hoàn tác';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'Theo hệ thống';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get backupExportSubtitle =>
      'Lưu một bản sao toàn bộ dữ liệu của bạn vào tệp.';

  @override
  String get backupExportTitle => 'Xuất bản sao lưu';

  @override
  String get backupPrivacyNote =>
      'Bản sao lưu nằm ở nơi bạn lưu. LifeOS không tải chúng lên bất kỳ đâu. Hãy giữ một bản gần đây bên ngoài điện thoại.';

  @override
  String get backupRestoreConfirm => 'Khôi phục';

  @override
  String get backupRestoreDialogBody =>
      'Dữ liệu hiện tại sẽ được thay bằng bản sao lưu. Một bản sao của dữ liệu hiện tại được giữ trên thiết bị trước.';

  @override
  String get backupRestoreDialogTitle => 'Khôi phục bản sao lưu này?';

  @override
  String get backupRestoreSubtitle =>
      'Thay dữ liệu hiện tại bằng một tệp sao lưu.';

  @override
  String get backupRestoreTitle => 'Khôi phục bản sao lưu';

  @override
  String get backupRestored => 'Đã khôi phục bản sao lưu.';

  @override
  String get backupSaved => 'Đã lưu bản sao lưu.';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsData => 'Dữ liệu';

  @override
  String settingsDaysCount(int count) {
    return '$count ngày';
  }

  @override
  String get settingsReminders => 'Nhắc nhở';

  @override
  String get settingsRemindersTileSubtitle =>
      'Nhắc tổng kết, giờ yên tĩnh, quyền riêng tư';

  @override
  String get settingsRemindersTileTitle => 'Nhắc nhở và giờ yên tĩnh';

  @override
  String get settingsReviews => 'Tổng kết';

  @override
  String get settingsRollingReviewCovers => 'Tổng kết nhanh gồm';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeSystem => 'Theo hệ thống';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get sharedNextWeek => 'Tuần sau';

  @override
  String get sharedPreviousWeek => 'Tuần trước';

  @override
  String get sharedThisWeek => 'Tuần này';

  @override
  String get sharedUnexpectedError => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get shellTabHabits => 'Thói quen';

  @override
  String get shellTabReview => 'Tổng kết';

  @override
  String get shellTabSchedule => 'Lịch';

  @override
  String get shellTabToday => 'Hôm nay';

  @override
  String get failureBackupCreateFailed => 'Chưa tạo được bản sao lưu.';

  @override
  String get failureBackupDamaged => 'Tệp sao lưu này bị hỏng.';

  @override
  String get failureBackupNewerVersion =>
      'Bản sao lưu này được tạo từ phiên bản LifeOS mới hơn. Hãy cập nhật ứng dụng trước.';

  @override
  String get failureBackupNotLifeOs =>
      'Tệp này không phải là bản sao lưu LifeOS.';

  @override
  String failureBackupRestoreFailed(String fileName) {
    return 'Chưa khôi phục được bản sao lưu. Dữ liệu trước đó của bạn vẫn được giữ trong $fileName.';
  }

  @override
  String get failureCaptureContentRequired => 'Hãy viết vài chữ để ghi lại.';

  @override
  String failureCaptureContentTooLong(int max) {
    return 'Ghi chú nhanh chỉ được dài tối đa $max ký tự.';
  }

  @override
  String get failureCaptureDeleteFailed => 'Chưa xóa được ghi chú nhanh.';

  @override
  String get failureCaptureDuplicateId =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureCaptureInboxLoadFailed => 'Chưa tải được Hộp thư nhanh.';

  @override
  String get failureCaptureLoadOneFailed => 'Chưa tải được ghi chú nhanh này.';

  @override
  String get failureCaptureNotFound => 'Ghi chú nhanh này không còn nữa.';

  @override
  String get failureCaptureSaveFailed => 'Chưa lưu được ghi chú nhanh.';

  @override
  String get failureCaptureStoredInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureCaptureUpdateFailed => 'Chưa cập nhật được ghi chú nhanh.';

  @override
  String get failureDatabaseDuplicate => 'Mục này đã có rồi.';

  @override
  String get failureHabitBeforeStart =>
      'Ngày đó ở trước thời điểm tạo thói quen.';

  @override
  String get failureHabitDuplicateId =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureHabitFutureDate =>
      'Bạn chỉ có thể ghi nhận cho hôm nay hoặc những ngày trước.';

  @override
  String get failureHabitLoadFailed => 'Chưa tải được danh sách thói quen.';

  @override
  String get failureHabitLoadOneFailed => 'Chưa tải được thói quen này.';

  @override
  String get failureHabitLogClearFailed =>
      'Chưa xóa được lần ghi nhận thói quen.';

  @override
  String get failureHabitLogSaveFailed =>
      'Chưa lưu được lần ghi nhận thói quen.';

  @override
  String get failureHabitLogsLoadFailed =>
      'Chưa tải được các lần ghi nhận thói quen.';

  @override
  String get failureHabitNameRequired => 'Hãy nhập tên thói quen.';

  @override
  String failureHabitNameTooLong(int max) {
    return 'Tên chỉ được dài tối đa $max ký tự.';
  }

  @override
  String get failureHabitNotFound => 'Thói quen này không còn nữa.';

  @override
  String get failureHabitNotScheduled =>
      'Thói quen này không có lịch vào ngày đó.';

  @override
  String get failureHabitRemoveFailed => 'Chưa xóa được thói quen.';

  @override
  String get failureHabitRemoved => 'Thói quen này đã được xóa.';

  @override
  String get failureHabitRemovedNotEditable =>
      'Thói quen này đã được xóa nên không thể sửa.';

  @override
  String get failureHabitSaveFailed => 'Chưa lưu được thói quen.';

  @override
  String get failureHabitStoredLogDateInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureHabitStoredLogStatusInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureHabitStoredWeekdayInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureHabitWeekdaysInvalid =>
      'Ngày trong tuần phải từ Thứ Hai đến Chủ Nhật.';

  @override
  String get failureHabitWeekdaysRequired =>
      'Hãy chọn ít nhất một ngày trong tuần.';

  @override
  String get failureReviewDuplicateId =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureReviewNoteLoadFailed => 'Chưa tải được ghi chú.';

  @override
  String get failureReviewNoteSaveFailed => 'Chưa lưu được ghi chú.';

  @override
  String get failureReviewPrioritiesLoadFailed =>
      'Chưa tải được các việc ưu tiên.';

  @override
  String get failureReviewPrioritiesSaveFailed =>
      'Chưa lưu được các việc ưu tiên.';

  @override
  String get failureReviewPriorityPickedTwice =>
      'Mỗi việc cần làm chỉ chọn được một lần.';

  @override
  String get failureReviewStoredNoteDateInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureReviewStoredWeekDateInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String failureReviewTooManyPriorities(int max) {
    return 'Bạn có thể chọn tối đa $max việc ưu tiên.';
  }

  @override
  String get failureReviewWeeklyLoadFailed => 'Chưa tải được tổng kết tuần.';

  @override
  String get failureReviewWeeklySaveFailed => 'Chưa lưu được ghi chú.';

  @override
  String get failureScheduleDateRequired => 'Hãy chọn ngày.';

  @override
  String get failureScheduleDuplicateId =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureScheduleEndBeforeStart =>
      'Giờ kết thúc cần muộn hơn giờ bắt đầu.';

  @override
  String get failureScheduleEndTimeInvalid =>
      'Giờ kết thúc phải là một giờ trong ngày.';

  @override
  String get failureScheduleLoadFailed => 'Chưa tải được lịch.';

  @override
  String get failureScheduleLoadOneFailed => 'Chưa tải được sự kiện này.';

  @override
  String get failureScheduleNotFound => 'Sự kiện này không còn nữa.';

  @override
  String get failureScheduleOneTimeWithWeekday =>
      'Sự kiện một lần không thể có thêm ngày trong tuần.';

  @override
  String get failureScheduleReminderOffsetInvalid =>
      'Nhắc nhở chỉ có thể vào lúc bắt đầu hoặc trước 5, 10 hay 15 phút.';

  @override
  String get failureScheduleRemoveFailed => 'Chưa xóa được sự kiện.';

  @override
  String get failureScheduleRemovedNotEditable =>
      'Sự kiện này đã được xóa nên không thể sửa.';

  @override
  String get failureScheduleSaveFailed => 'Chưa lưu được sự kiện.';

  @override
  String get failureScheduleStartTimeInvalid =>
      'Giờ bắt đầu phải là một giờ trong ngày.';

  @override
  String get failureScheduleStoredEntryInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureScheduleTitleRequired => 'Hãy nhập tiêu đề.';

  @override
  String failureScheduleTitleTooLong(int max) {
    return 'Tiêu đề chỉ được dài tối đa $max ký tự.';
  }

  @override
  String get failureScheduleWeekdayRequired => 'Hãy chọn một ngày trong tuần.';

  @override
  String get failureScheduleWeeklyWithDate =>
      'Sự kiện hằng tuần không thể có thêm ngày cụ thể.';

  @override
  String get failureSettingsLoadFailed => 'Chưa tải được cài đặt.';

  @override
  String failureSettingsRollingReviewDaysOutOfRange(int min, int max) {
    return 'Tổng kết nhanh có thể bao gồm từ $min đến $max ngày.';
  }

  @override
  String get failureSettingsSaveFailed => 'Chưa lưu được cài đặt.';

  @override
  String get failureSettingsTimeInvalid =>
      'Mỗi mốc giờ phải là một giờ trong ngày.';

  @override
  String failureTaskAlreadyInStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'todo': 'Cần làm',
      'inProgress': 'Đang làm',
      'done': 'Xong',
      'archived': 'Đã lưu trữ',
      'other': '$status',
    });
    return 'Việc cần làm này đã ở trạng thái “$_temp0”.';
  }

  @override
  String get failureTaskArchivedNotEditable =>
      'Không thể sửa việc cần làm đã lưu trữ. Hãy khôi phục việc này trước.';

  @override
  String failureTaskAreaTooLong(int max) {
    return 'Lĩnh vực chỉ được dài tối đa $max ký tự.';
  }

  @override
  String get failureTaskAreasLoadFailed => 'Chưa tải được danh sách lĩnh vực.';

  @override
  String get failureTaskChangedMeanwhile =>
      'Việc cần làm này vừa được thay đổi. Vui lòng thử lại.';

  @override
  String get failureTaskDuplicateId =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureTaskLoadFailed => 'Chưa tải được danh sách việc cần làm.';

  @override
  String get failureTaskLoadOneFailed => 'Chưa tải được việc cần làm này.';

  @override
  String get failureTaskNotFound => 'Việc cần làm này không còn nữa.';

  @override
  String get failureTaskOnlyArchivedRestorable =>
      'Chỉ có thể khôi phục việc cần làm đã lưu trữ.';

  @override
  String get failureTaskOnlyOpenReschedulable =>
      'Chỉ có thể dời ngày cho việc cần làm chưa xong.';

  @override
  String get failureTaskSaveFailed => 'Chưa lưu được việc cần làm.';

  @override
  String failureTaskStatusChangeNotAllowed(String from, String to) {
    String _temp0 = intl.Intl.selectLogic(from, {
      'todo': 'Cần làm',
      'inProgress': 'Đang làm',
      'done': 'Xong',
      'archived': 'Đã lưu trữ',
      'other': '$from',
    });
    String _temp1 = intl.Intl.selectLogic(to, {
      'todo': 'Cần làm',
      'inProgress': 'Đang làm',
      'done': 'Xong',
      'archived': 'Đã lưu trữ',
      'other': '$to',
    });
    return 'Không thể chuyển việc cần làm từ “$_temp0” sang “$_temp1”.';
  }

  @override
  String get failureTaskStatusUpdateFailed =>
      'Chưa cập nhật được trạng thái việc cần làm.';

  @override
  String get failureTaskStoredPriorityInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureTaskStoredStatusInvalid =>
      'Dữ liệu trong app bị lỗi. Hãy thử lại, hoặc khôi phục từ bản sao lưu.';

  @override
  String get failureTaskTitleRequired => 'Hãy nhập tiêu đề.';

  @override
  String failureTaskTitleTooLong(int max) {
    return 'Tiêu đề chỉ được dài tối đa $max ký tự.';
  }

  @override
  String get habitsActionsTooltip => 'Tùy chọn thói quen';

  @override
  String get habitsClear => 'Xóa ghi nhận';

  @override
  String habitsClearForTodaySemantic(String name) {
    return 'Xóa ghi nhận hôm nay của $name';
  }

  @override
  String get habitsClearTodayLog => 'Xóa ghi nhận hôm nay';

  @override
  String habitsCompletion(int completed, int scheduled) {
    return 'Hoàn thành $completed/$scheduled';
  }

  @override
  String habitsCompletionWithSkipped(
    int completed,
    int scheduled,
    int skipped,
  ) {
    return 'Hoàn thành $completed/$scheduled, bỏ qua $skipped';
  }

  @override
  String get habitsDetailFallbackTitle => 'Thói quen';

  @override
  String get habitsEditHabit => 'Sửa thói quen';

  @override
  String get habitsEmptyMessage => 'Chạm \"Thói quen mới\" để thêm.';

  @override
  String get habitsEmptyTitle => 'Chưa có thói quen nào';

  @override
  String get habitsEveryDay => 'Mỗi ngày';

  @override
  String get habitsFieldDescription => 'Mô tả';

  @override
  String get habitsFieldName => 'Tên';

  @override
  String get habitsLogActionsTooltip => 'Tùy chọn ghi nhận';

  @override
  String get habitsMarkCompleted => 'Đánh dấu đã hoàn thành';

  @override
  String habitsMarkCompletedTodaySemantic(String name) {
    return 'Đánh dấu $name đã hoàn thành hôm nay';
  }

  @override
  String get habitsMarkSkipped => 'Đánh dấu bỏ qua';

  @override
  String get habitsNewHabit => 'Thói quen mới';

  @override
  String get habitsNoScheduledDaysYet => 'Tuần này chưa có ngày nào theo lịch';

  @override
  String get habitsNoneScheduledToday =>
      'Hôm nay không có thói quen nào theo lịch.';

  @override
  String get habitsNotFoundMessage => 'Thói quen đã bị xóa hoặc không tồn tại.';

  @override
  String get habitsNotFoundTitle => 'Không tìm thấy thói quen';

  @override
  String get habitsNotScheduledTodaySemantic => 'Hôm nay không có lịch';

  @override
  String get habitsRemove => 'Xóa';

  @override
  String get habitsRemoveDialogMessage =>
      'Thói quen sẽ không còn hiện trong danh sách. Lịch sử vẫn được giữ lại.';

  @override
  String get habitsRemoveDialogTitle => 'Xóa thói quen?';

  @override
  String get habitsRemovedMessage => 'Thói quen này đã bị xóa.';

  @override
  String get habitsRepeatsOn => 'Lặp lại vào';

  @override
  String get habitsSkipToday => 'Bỏ qua hôm nay';

  @override
  String get habitsSkippedToday => 'Hôm nay đã bỏ qua';

  @override
  String get habitsStatusBeforeCreated => 'Trước khi tạo thói quen';

  @override
  String get habitsStatusCompleted => 'Đã hoàn thành';

  @override
  String get habitsStatusNotLogged => 'Chưa ghi nhận';

  @override
  String get habitsStatusSkipped => 'Đã bỏ qua';

  @override
  String get habitsStatusUpcoming => 'Sắp tới';

  @override
  String get habitsTitle => 'Thói quen';

  @override
  String get habitsTodaySectionTitle => 'Thói quen hôm nay';

  @override
  String get habitsViewHabits => 'Xem thói quen';

  @override
  String get habitsWeeklyCompletionSemantic => 'Mức hoàn thành trong tuần';

  @override
  String get remindersActionSkip => 'Bỏ qua';

  @override
  String get remindersActionSnooze => 'Báo lại 10 phút';

  @override
  String get remindersAllow => 'Cho phép';

  @override
  String get remindersAllowed => 'Thông báo đã được cho phép';

  @override
  String get remindersChannelDescription =>
      'Nhắc nhở lịch trình và tổng kết mà bạn đã bật.';

  @override
  String get remindersChannelName => 'Nhắc nhở';

  @override
  String get remindersChecking => 'Đang kiểm tra thông báo...';

  @override
  String get remindersEventNote =>
      'Nhắc nhở cho sự kiện được đặt ngay trong từng sự kiện ở Lịch trình. Nhắc nhở có thể đến trễ vài phút để tiết kiệm pin.';

  @override
  String get remindersHideNamesSubtitle =>
      'Hiển thị \"Nhắc nhở từ LifeOS\" thay thế.';

  @override
  String get remindersHideNamesTitle => 'Ẩn tên sự kiện trong thông báo';

  @override
  String get remindersNotifHiddenTitle => 'Nhắc nhở từ LifeOS';

  @override
  String remindersNotifRollingBody(int days) {
    return 'Nhìn nhanh $days ngày vừa qua.';
  }

  @override
  String get remindersNotifRollingTitle => 'Tổng kết nhanh';

  @override
  String remindersNotifStartsIn(int minutes, String time) {
    return 'Bắt đầu sau $minutes phút ($time)';
  }

  @override
  String remindersNotifStartsNow(String time) {
    return 'Bắt đầu ngay bây giờ ($time)';
  }

  @override
  String get remindersNotifWeeklyBody =>
      'Nhìn lại tuần qua và lên kế hoạch cho tuần tới.';

  @override
  String get remindersNotifWeeklyTitle => 'Tổng kết tuần';

  @override
  String get remindersNotifWrapUpBody =>
      'Vài phút để khép lại một ngày, nếu bạn muốn.';

  @override
  String get remindersNotificationsOff => 'Thông báo đang tắt';

  @override
  String get remindersNotificationsOffHelp =>
      'Nhắc nhở sẽ không hiện ra. Nếu nút Cho phép không mở hộp thoại, hãy bật trong cài đặt hệ thống: Ứng dụng > LifeOS > Thông báo.';

  @override
  String get remindersOff => 'Tắt';

  @override
  String get remindersQuietEnds => 'Kết thúc';

  @override
  String get remindersQuietNote =>
      'Sẽ không có nhắc nhở nào trong khoảng thời gian này.';

  @override
  String get remindersQuietStarts => 'Bắt đầu';

  @override
  String remindersRollingReviewTitle(int days) {
    return 'Tổng kết nhanh (mỗi $days ngày)';
  }

  @override
  String get remindersSectionPrivacy => 'Riêng tư';

  @override
  String get remindersSectionQuietHours => 'Giờ yên tĩnh';

  @override
  String get remindersSectionReviews => 'Tổng kết';

  @override
  String get remindersStatusUnknown => 'Chưa rõ trạng thái thông báo';

  @override
  String get remindersTitle => 'Nhắc nhở';

  @override
  String get remindersWeeklyReviewTitle => 'Tổng kết tuần (Chủ nhật)';

  @override
  String get remindersWrapUpTitle => 'Tổng kết ngày';

  @override
  String get captureActionsTooltip => 'Thao tác với mục ghi nhanh';

  @override
  String get captureConvertToTask => 'Chuyển thành việc cần làm';

  @override
  String get captureDeleteMessage => 'Không thể hoàn tác thao tác này.';

  @override
  String get captureDeleteTitle => 'Xóa mục ghi nhanh?';

  @override
  String get captureFabLabel => 'Ghi nhanh';

  @override
  String get captureHint => 'Một việc, một ý tưởng, điều cần nhớ...';

  @override
  String captureInboxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trong Hộp thư nhanh',
    );
    return '$_temp0';
  }

  @override
  String get captureInboxEmptyMessage =>
      'Những mục đã ghi sẽ nằm đây cho đến khi bạn xử lý.';

  @override
  String get captureInboxEmptyTitle => 'Hộp thư nhanh đang trống';

  @override
  String get captureInboxTitle => 'Hộp thư nhanh';

  @override
  String get captureKeepAsNote => 'Giữ làm ghi chú';

  @override
  String get captureMoveToInbox => 'Chuyển về Hộp thư nhanh';

  @override
  String get captureNotesEmptyMessage =>
      'Những mục bạn giữ lại làm ghi chú sẽ hiện ở đây.';

  @override
  String get captureNotesEmptyTitle => 'Chưa có ghi chú';

  @override
  String get captureNotesTitle => 'Ghi chú';

  @override
  String get captureQuickTitle => 'Ghi nhanh';

  @override
  String get captureSavedToInbox => 'Đã lưu vào Hộp thư nhanh';

  @override
  String get captureTaskCreated => 'Đã tạo việc cần làm';

  @override
  String reviewCompletion(int completed, int scheduled) {
    return 'Xong $completed/$scheduled';
  }

  @override
  String reviewCompletionSkipped(int completed, int scheduled, int skipped) {
    return 'Xong $completed/$scheduled, bỏ qua $skipped';
  }

  @override
  String get reviewDailyWrapUpSubtitle => 'Khép lại hôm nay trong vài phút';

  @override
  String get reviewDailyWrapUpTitle => 'Tổng kết ngày';

  @override
  String get reviewDoneTodayTitle => 'Đã xong hôm nay';

  @override
  String reviewDueOn(String date) {
    return 'Hạn $date';
  }

  @override
  String get reviewDueToday => 'Đến hạn hôm nay';

  @override
  String get reviewEarlierEmpty => 'Không có việc nào tồn từ những ngày trước.';

  @override
  String get reviewEarlierSubtitle => 'Việc còn mở đã quá hạn.';

  @override
  String get reviewEarlierTitle => 'Từ những ngày trước';

  @override
  String get reviewHabitCompletionSemantics =>
      'Mức hoàn thành thói quen tuần này';

  @override
  String get reviewHabitNotScheduled => 'Không có lịch trong những ngày này.';

  @override
  String reviewHabitProgress(int completed, int scheduled) {
    return 'Xong $completed/$scheduled ngày dự định.';
  }

  @override
  String reviewHabitProgressSkipped(int completed, int scheduled, int skipped) {
    return 'Xong $completed/$scheduled ngày dự định, bỏ qua $skipped.';
  }

  @override
  String get reviewHabitsTitle => 'Thói quen';

  @override
  String get reviewInboxEmpty => 'Hộp thư nhanh đang trống.';

  @override
  String reviewInboxWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục đang chờ.',
    );
    return '$_temp0';
  }

  @override
  String get reviewMovedToTomorrow => 'Đã chuyển sang ngày mai';

  @override
  String get reviewNoActiveHabits => 'Chưa có thói quen nào đang hoạt động.';

  @override
  String get reviewNoHabitsThisWeek =>
      'Tuần này chưa có thói quen nào được lên lịch.';

  @override
  String get reviewNoOpenTasksToPick => 'Không có việc nào đang mở để chọn.';

  @override
  String get reviewNoTasksCompleted => 'Tuần này chưa có việc nào xong.';

  @override
  String get reviewNotesLabel => 'Tuần này thế nào?';

  @override
  String get reviewNotesSave => 'Lưu ghi chú';

  @override
  String get reviewNotesSaved => 'Đã lưu ghi chú.';

  @override
  String get reviewNotesTitle => 'Ghi chú';

  @override
  String get reviewNothingDoneToday =>
      'Hôm nay chưa đánh dấu việc nào xong. Không sao cả.';

  @override
  String get reviewNothingOpenToday => 'Không còn việc nào đến hạn hôm nay.';

  @override
  String reviewOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count việc đang mở.',
    );
    return '$_temp0';
  }

  @override
  String get reviewOpenInbox => 'Mở Hộp thư nhanh';

  @override
  String reviewPickLimit(int max) {
    return 'Chọn tối đa $max việc ưu tiên.';
  }

  @override
  String get reviewReschedule => 'Dời lịch';

  @override
  String get reviewRescheduled => 'Đã dời lịch';

  @override
  String get reviewRollingDoneTitle => 'Đã xong';

  @override
  String get reviewRollingNothingDone =>
      'Những ngày này chưa có việc nào được đánh dấu xong.';

  @override
  String reviewRollingPeriod(int days, String start, String end) {
    return '$days ngày qua: $start đến $end';
  }

  @override
  String get reviewRollingSubtitle => 'Nhìn lại vài ngày gần đây';

  @override
  String get reviewRollingTitle => 'Tổng kết nhanh';

  @override
  String get reviewStillOpenTitle => 'Còn mở';

  @override
  String reviewTasksCompletedCount(int count) {
    return 'Việc đã xong: $count';
  }

  @override
  String get reviewTasksCompletedTitle => 'Việc đã xong';

  @override
  String get reviewTitle => 'Tổng kết';

  @override
  String get reviewTodayPriorities => 'Việc ưu tiên hôm nay';

  @override
  String get reviewTomorrowButton => 'Ngày mai';

  @override
  String reviewTomorrowPrioritiesSubtitle(int max) {
    return 'Chọn tối đa $max. Chúng sẽ hiện đầu tiên ở Hôm nay.';
  }

  @override
  String get reviewTomorrowPrioritiesTitle => 'Việc ưu tiên ngày mai';

  @override
  String get reviewViewAllTasks => 'Xem tất cả việc';

  @override
  String get reviewWrapUpIntro =>
      'Vài phút để khép lại một ngày. Bỏ qua phần nào tùy bạn.';

  @override
  String get reviewWrapUpNoteHint => 'Không bắt buộc';

  @override
  String get reviewWrapUpNoteTitle => 'Ghi chú về hôm nay';

  @override
  String scheduleDayHeadingToday(String day) {
    return '$day (hôm nay)';
  }

  @override
  String get scheduleEditEvent => 'Sửa sự kiện';

  @override
  String get scheduleEmptyWeekMessage => 'Chạm \"Sự kiện mới\" để thêm.';

  @override
  String get scheduleEmptyWeekTitle => 'Tuần này chưa có sự kiện';

  @override
  String scheduleEnds(String time) {
    return 'Kết thúc $time';
  }

  @override
  String get scheduleEventNotFound => 'Không tìm thấy sự kiện';

  @override
  String get scheduleEventRemovedMessage =>
      'Sự kiện này đã được xóa khỏi lịch của bạn.';

  @override
  String get scheduleFieldDescription => 'Mô tả';

  @override
  String get scheduleFieldTitle => 'Tiêu đề';

  @override
  String get scheduleKindOneTime => 'Một lần';

  @override
  String get scheduleKindWeekly => 'Hằng tuần';

  @override
  String get scheduleNewEvent => 'Sự kiện mới';

  @override
  String get scheduleNoEventsDay => 'Không có sự kiện';

  @override
  String get scheduleNoEventsToday => 'Hôm nay không có sự kiện.';

  @override
  String get scheduleOneTimeEventLabel => 'Sự kiện một lần';

  @override
  String get scheduleReminder => 'Nhắc nhở';

  @override
  String get scheduleReminderAtStart => 'Lúc bắt đầu';

  @override
  String scheduleReminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Trước $minutes phút',
    );
    return '$_temp0';
  }

  @override
  String get scheduleReminderOff => 'Tắt';

  @override
  String get scheduleRemove => 'Xóa';

  @override
  String get scheduleRemoveEventBody =>
      'Sự kiện sẽ không còn hiện trong lịch của bạn.';

  @override
  String get scheduleRemoveEventTitle => 'Xóa sự kiện?';

  @override
  String get scheduleRepeatsEvery => 'Lặp lại vào';

  @override
  String scheduleStarts(String time) {
    return 'Bắt đầu $time';
  }

  @override
  String get scheduleTitle => 'Lịch';

  @override
  String get scheduleTodaySectionTitle => 'Lịch hôm nay';

  @override
  String get scheduleViewSchedule => 'Xem lịch';

  @override
  String get scheduleWeeklyEventLabel => 'Sự kiện hằng tuần';

  @override
  String get todayInboxTooltip => 'Hộp thư nhanh';

  @override
  String todayNextTitle(String title) {
    return 'Tiếp theo: $title';
  }

  @override
  String get todayNothingElse => 'Hôm nay không còn gì trong lịch';

  @override
  String get todayNothingPlanned => 'Hôm nay chưa có gì được lên kế hoạch.';

  @override
  String todayNowTitle(String title) {
    return 'Đang diễn ra: $title';
  }

  @override
  String todayProgressCount(int completed, int total) {
    return 'Đã xong $completed/$total việc hôm nay';
  }

  @override
  String get todayProgressSemantics => 'Tiến độ hôm nay';

  @override
  String todayProgressUnavailable(String message) {
    return 'Chưa xem được tiến độ. $message';
  }

  @override
  String get todayRestOfDay => 'Phần còn lại của ngày là của bạn.';

  @override
  String get todaySettingsTooltip => 'Cài đặt';

  @override
  String get todayTitle => 'Hôm nay';

  @override
  String get tasksActionArchive => 'Lưu trữ';

  @override
  String get tasksActionMarkDone => 'Đánh dấu là Xong';

  @override
  String get tasksActionMarkInProgress => 'Đánh dấu là Đang làm';

  @override
  String get tasksActionMarkTodo => 'Đánh dấu là Cần làm';

  @override
  String get tasksActionRestore => 'Khôi phục';

  @override
  String get tasksActionsTooltip => 'Tác vụ cho việc';

  @override
  String get tasksArchivedMessage =>
      'Việc này đã được lưu trữ. Hãy khôi phục để chỉnh sửa.';

  @override
  String get tasksArchivedTask => 'Việc đã lưu trữ';

  @override
  String tasksCheckboxMarkDone(String title) {
    return 'Đánh dấu $title là đã xong';
  }

  @override
  String tasksCheckboxMarkTodo(String title) {
    return 'Đánh dấu $title là chưa xong';
  }

  @override
  String get tasksClearDueDate => 'Xóa hạn';

  @override
  String tasksDueOn(String date) {
    return 'Hạn $date';
  }

  @override
  String get tasksEditTask => 'Sửa việc';

  @override
  String tasksEmptyFiltered(String filter) {
    return 'Không có việc nào ở mục $filter';
  }

  @override
  String get tasksEmptyMessage => 'Nhấn \"Việc mới\" để thêm.';

  @override
  String get tasksEmptyTitle => 'Chưa có việc nào';

  @override
  String get tasksFieldArea => 'Lĩnh vực';

  @override
  String get tasksFieldAreaHelper => 'Chọn một gợi ý bên dưới hoặc tự nhập.';

  @override
  String get tasksFieldDescription => 'Mô tả';

  @override
  String get tasksFieldDueDate => 'Hạn';

  @override
  String get tasksFieldPriority => 'Ưu tiên';

  @override
  String get tasksFieldTitle => 'Tiêu đề';

  @override
  String get tasksFilterActive => 'Đang mở';

  @override
  String get tasksNewTask => 'Việc mới';

  @override
  String get tasksNoDueDate => 'Không có hạn';

  @override
  String get tasksNotFoundTitle => 'Không tìm thấy việc này';

  @override
  String get tasksOverdueNoticeSubtitle =>
      'Khi nào tiện, bạn hãy làm tiếp hoặc dời lại nhé.';

  @override
  String tasksOverdueNoticeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count việc từ những ngày trước vẫn còn mở',
    );
    return '$_temp0';
  }

  @override
  String tasksOverdueOn(String date) {
    return 'Quá hạn $date';
  }

  @override
  String get tasksPriorityHigh => 'Cao';

  @override
  String tasksPriorityLabel(String priority) {
    return 'Ưu tiên $priority';
  }

  @override
  String get tasksPriorityLow => 'Thấp';

  @override
  String get tasksPriorityMedium => 'Vừa';

  @override
  String get tasksQuickCaptureTooltip => 'Ghi nhanh';

  @override
  String get tasksStatusArchived => 'Đã lưu trữ';

  @override
  String get tasksStatusDone => 'Xong';

  @override
  String get tasksStatusInProgress => 'Đang làm';

  @override
  String get tasksStatusTodo => 'Cần làm';

  @override
  String get tasksTitle => 'Việc cần làm';

  @override
  String get tasksTodayEmpty => 'Hôm nay không có việc nào đến hạn.';

  @override
  String get tasksTodayTitle => 'Việc hôm nay';

  @override
  String get tasksViewAll => 'Xem tất cả việc';
}
