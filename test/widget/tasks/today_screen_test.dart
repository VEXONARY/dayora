import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/di/app_providers.dart';
import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/screens/today_screen.dart';
import 'package:dayora/features/tasks/presentation/widgets/overdue_tasks_section.dart';
import 'fake_task_repository.dart';

void main() {
  final fixedToday = DateTime(2027, 1, 1, 9, 0);

  testWidgets('TodayScreen shows empty state when no tasks exist',
      (tester) async {
    final repo = FakeTaskRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(FakeClock(fixedToday)),
        ],
        child: const MaterialApp(
          home: TodayScreen(overdueSection: OverdueTasksSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin tareas para hoy'), findsOneWidget);
    expect(find.text('2027-01-01'), findsOneWidget);
  });

  testWidgets(
      'TodayScreen separates timed/untimed tasks and toggles completion',
      (tester) async {
    final repo = FakeTaskRepository(
      initialTasks: [
        Task(
          id: 't1',
          title: 'Standup',
          scheduledDate: LocalDate(2027, 1, 1),
          scheduledTime: LocalTimeOfDay(9, 30),
          createdAtEpochMs: 1000,
          updatedAtEpochMs: 1000,
        ),
        Task(
          id: 't2',
          title: 'Buy coffee',
          scheduledDate: LocalDate(2027, 1, 1),
          priority: TaskPriority.high,
          createdAtEpochMs: 1000,
          updatedAtEpochMs: 1000,
        ),
      ],
    );
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(FakeClock(fixedToday)),
        ],
        child: const MaterialApp(
          home: TodayScreen(overdueSection: OverdueTasksSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Con hora'), findsOneWidget);
    expect(find.text('Sin hora'), findsOneWidget);
    expect(find.text('Standup'), findsOneWidget);
    expect(find.text('Buy coffee'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('TodayScreen displays overdue banner separately', (tester) async {
    final repo = FakeTaskRepository(
      initialTasks: [
        Task(
          id: 'old-1',
          title: 'Past task',
          scheduledDate: LocalDate(2026, 12, 30),
          createdAtEpochMs: 1000,
          updatedAtEpochMs: 1000,
        ),
      ],
    );
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(FakeClock(fixedToday)),
        ],
        child: const MaterialApp(
          home: TodayScreen(overdueSection: OverdueTasksSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pendientes de días anteriores'), findsOneWidget);
    expect(find.text('Revisar'), findsOneWidget);
  });
}
