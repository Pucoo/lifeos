import 'package:go_router/go_router.dart';

import '../features/capture/presentation/screens/inbox_screen.dart';
import '../features/capture/presentation/widgets/quick_capture_sheet.dart';
import '../features/dashboard/presentation/screens/today_screen.dart';
import '../features/reminders/presentation/screens/reminder_settings_screen.dart';
import '../features/review/presentation/screens/daily_wrap_up_screen.dart';
import '../features/review/presentation/screens/rolling_review_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../shared/widgets/bottom_sheet_page.dart';
import '../features/habits/presentation/screens/habit_detail_screen.dart';
import '../features/habits/presentation/screens/habit_form_screen.dart';
import '../features/habits/presentation/screens/habits_screen.dart';
import '../features/review/presentation/screens/review_screen.dart';
import '../features/schedule/presentation/screens/schedule_form_screen.dart';
import '../features/schedule/presentation/screens/schedule_screen.dart';
import '../features/tasks/presentation/screens/task_form_screen.dart';
import '../features/tasks/presentation/screens/task_list_screen.dart';
import 'root_shell.dart';

/// Route paths, per design.md section 3.
class AppRoutes {
  // Bottom navigation tabs.
  static const today = '/today';
  static const schedule = '/schedule';
  static const habits = '/habits';
  static const review = '/review';

  // Full-screen task routes, outside the tab shell.
  static const tasks = '/tasks';
  static const newTask = '/tasks/new';
  static String editTask(String id) => '/tasks/${Uri.encodeComponent(id)}/edit';

  // Full-screen schedule routes, outside the tab shell.
  static const newSchedule = '/schedule/new';
  static String editSchedule(String id) =>
      '/schedule/${Uri.encodeComponent(id)}/edit';

  // Full-screen habit routes, outside the tab shell.
  static const newHabit = '/habits/new';
  static String habitDetail(String id) => '/habits/${Uri.encodeComponent(id)}';
  static String editHabit(String id) =>
      '/habits/${Uri.encodeComponent(id)}/edit';

  // 1.0 screens, outside the tab shell.
  static const capture = '/capture';
  static const inbox = '/inbox';
  static const wrapUp = '/wrap-up';
  static const rollingReview = '/rolling-review';
  static const settings = '/settings';
  static const reminderSettings = '/settings/reminders';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.today,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return RootShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.today,
              builder: (context, state) => const TodayScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.schedule,
              builder: (context, state) => const ScheduleScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.habits,
              builder: (context, state) => const HabitsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.review,
              builder: (context, state) => const ReviewScreen(),
            ),
          ],
        ),
      ],
    ),
    // Declared outside the shell, so the bottom navigation is hidden and
    // the system back button returns to the screen that pushed them.
    // `/habits/new` is declared before `/habits/:id` so it is not read as an
    // id.
    GoRoute(
      path: AppRoutes.newHabit,
      builder: (context, state) => const HabitFormScreen(),
    ),
    // Detail and edit are siblings, not parent and child, so opening the edit
    // screen does not add the detail screen under it.
    GoRoute(
      path: '/habits/:id/edit',
      builder: (context, state) =>
          HabitFormScreen(habitId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/habits/:id',
      builder: (context, state) =>
          HabitDetailScreen(habitId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.newSchedule,
      builder: (context, state) => const ScheduleFormScreen(),
    ),
    GoRoute(
      path: '/schedule/:id/edit',
      builder: (context, state) =>
          ScheduleFormScreen(entryId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.capture,
      pageBuilder: (context, state) => BottomSheetPage<bool>(
        key: state.pageKey,
        child: const QuickCaptureSheet(),
      ),
    ),
    GoRoute(
      path: AppRoutes.inbox,
      builder: (context, state) => const InboxScreen(),
    ),
    GoRoute(
      path: AppRoutes.wrapUp,
      builder: (context, state) => const DailyWrapUpScreen(),
    ),
    GoRoute(
      path: AppRoutes.rollingReview,
      builder: (context, state) => const RollingReviewScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'reminders',
          builder: (context, state) => const ReminderSettingsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.tasks,
      builder: (context, state) => const TaskListScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const TaskFormScreen(),
        ),
        GoRoute(
          path: ':id/edit',
          builder: (context, state) =>
              TaskFormScreen(taskId: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
