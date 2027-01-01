import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/widgets/reschedule_sheet.dart';

/// Banner shown separately on TodayScreen when pending overdue tasks exist.
class OverdueTasksSection extends ConsumerWidget {
  const OverdueTasksSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overdueAsync = ref.watch(overdueTasksProvider);
    final overdue = overdueAsync.value ?? const [];
    if (overdue.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              Icons.history,
              color: colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pendientes de días anteriores',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  Text(
                    '${overdue.length} tarea(s) sin completar',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.tonal(
              onPressed: () => RescheduleSheet.show(
                context,
                overdueTasks: overdue,
              ),
              child: const Text('Revisar'),
            ),
          ],
        ),
      ),
    );
  }
}
