import 'package:go_router/go_router.dart';

import '../features/dashboard/presentation/screens/today_screen.dart';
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
