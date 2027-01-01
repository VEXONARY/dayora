import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/di/app_providers.dart';
import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/screens/planner_screen.dart';
import 'fake_task_repository.dart';

void main() {
  testWidgets('PlannerScreen quick Mañana action switches to tomorrow tasks',
      (tester) async {
    final fixedToday = DateTime(2027, 1, 1, 9, 0);
    final repo = FakeTaskRepository(
      initialTasks: [
        Task(
          id: 'tmr-1',
          title: 'Tomorrow task',
          scheduledDate: LocalDate(2027, 1, 2),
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
        child: const MaterialApp(home: PlannerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hoy · 2027-01-01'), findsOneWidget);
    expect(find.text('Día despejado'), findsOneWidget);

    await tester.tap(find.text('Mañana'));
    await tester.pumpAndSettle();

    expect(find.text('Mañana · 2027-01-02'), findsOneWidget);
    expect(find.text('Tomorrow task'), findsOneWidget);
  });
}
