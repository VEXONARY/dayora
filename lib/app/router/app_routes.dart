/// Central route names/paths for GoRouter.
/// Keep in sync with docs/ood_architecture/di_riverpod_y_gorouter.md.
abstract final class AppRoutes {
  static const String today = '/today';
  static const String planner = '/planner';
  static const String habits = '/habits';
  static const String stats = '/stats';
  static const String settings = '/settings';

  static const String onboarding = '/onboarding';
  static const String routines = '/routines';
  static const String widgetsConfig = '/widgets-config';

  static const String taskDetail = '/tasks/:taskId';
  static const String habitDetail = '/habits/:habitId';

  static String taskDetailPath(String taskId) => '/tasks/$taskId';
  static String habitDetailPath(String habitId) => '/habits/$habitId';
}
