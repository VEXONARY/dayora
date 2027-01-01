import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/app.dart';
import 'package:dayora/app/di/app_providers.dart';
import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'tasks/fake_task_repository.dart';

void main() {
  testWidgets('App shell shows 5 tabs and switches sections', (tester) async {
    final repo = FakeTaskRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(FakeClock(DateTime(2027, 1, 1, 9, 0))),
        ],
        child: const DayoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Initial tab: Today
    expect(find.widgetWithText(AppBar, 'Hoy'), findsOneWidget);
    expect(find.text('Planificar'), findsWidgets);

    // Bottom navigation destinations exist.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Hoy'), findsWidgets);
    expect(find.text('Hábitos'), findsWidgets);
    expect(find.text('Estadísticas'), findsWidgets);
    expect(find.text('Ajustes'), findsWidgets);

    // Switch to Planner tab.
    await tester.tap(find.text('Planificar').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Planificar'), findsOneWidget);

    // Switch to Settings tab.
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Ajustes'), findsOneWidget);
  });
}
