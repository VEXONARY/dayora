import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/router/app_routes.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/screens/planner_screen.dart';
import 'package:dayora/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:dayora/features/tasks/presentation/screens/today_screen.dart';
import 'package:dayora/features/tasks/presentation/widgets/overdue_tasks_section.dart';
import 'package:dayora/features/tasks/presentation/widgets/task_form_sheet.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.today,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Bienvenida',
          message: 'Onboarding se configurará en Fase 6.',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                name: 'today',
                builder: (context, state) => TodayScreen(
                  overdueSection: const OverdueTasksSection(),
                  onAddTask: () => TaskFormSheet.show(
                    context,
                    initialDate: ref.read(todayDateProvider),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.planner,
                name: 'planner',
                builder: (context, state) => const PlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.habits,
                name: 'habits',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Hábitos',
                  message: 'Tus hábitos y rachas aparecerán aquí.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                name: 'stats',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Estadísticas',
                  message: 'Tu progreso semanal y mensual aparecerá aquí.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Ajustes',
                  message: 'Preferencias, cuenta y copias de seguridad.',
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.routines,
        name: 'routines',
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Rutinas y ejercicio',
          message: 'Plantillas de rutinas (Fase 4).',
        ),
      ),
      GoRoute(
        path: AppRoutes.widgetsConfig,
        name: 'widgets-config',
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Widgets',
          message: 'Configuración de widgets (Fase 7).',
        ),
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        name: 'task-detail',
        builder: (context, state) {
          final taskId = state.pathParameters['taskId'] ?? '';
          return TaskDetailScreen(taskId: taskId);
        },
      ),
      GoRoute(
        path: AppRoutes.habitDetail,
        name: 'habit-detail',
        builder: (context, state) {
          final habitId = state.pathParameters['habitId'] ?? '';
          return _PlaceholderScreen(
            title: 'Detalle de hábito',
            message: 'Hábito: $habitId',
          );
        },
      ),
    ],
  );
});

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Hoy',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Planificar',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Hábitos',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Estadísticas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
