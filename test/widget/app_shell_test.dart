import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/app.dart';

void main() {
  testWidgets('App shell shows 5 tabs and switches sections', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DayoraApp()));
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
