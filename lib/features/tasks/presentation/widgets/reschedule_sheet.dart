import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/core/widgets/confirm_action_dialog.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';

/// Explicit bottom sheet to reschedule or discard selected overdue tasks.
/// Tasks are never moved automatically.
class RescheduleSheet extends ConsumerStatefulWidget {
  const RescheduleSheet({super.key, required this.overdueTasks});

  final List<Task> overdueTasks;

  static Future<void> show(
    BuildContext context, {
    required List<Task> overdueTasks,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RescheduleSheet(overdueTasks: overdueTasks),
    );
  }

  @override
  ConsumerState<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends ConsumerState<RescheduleSheet> {
  late final Set<String> _selectedIds;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.overdueTasks.map((t) => t.id).toSet();
  }

  Future<void> _moveToDate({required bool tomorrow}) async {
    if (_selectedIds.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    final today = ref.read(todayDateProvider);
    final target = tomorrow ? today.addDays(1) : today;
    await ref.read(tasksActionsProvider).rescheduleOverdue(
          taskIds: _selectedIds.toList(),
          targetDate: target,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _discardSelected() async {
    if (_selectedIds.isEmpty || _submitting) return;
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Descartar tareas pendientes',
      message:
          'Se marcarán ${_selectedIds.length} tarea(s) como descartadas. ¿Continuar?',
      confirmLabel: 'Descartar',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _submitting = true);
    await ref.read(tasksActionsProvider).discardOverdue(
          taskIds: _selectedIds.toList(),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pendientes de días anteriores',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Elige qué tareas mover o descartar. Nada se mueve automáticamente.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.overdueTasks.length,
                itemBuilder: (context, index) {
                  final task = widget.overdueTasks[index];
                  final selected = _selectedIds.contains(task.id);
                  return CheckboxListTile(
                    value: selected,
                    title: Text(task.title),
                    subtitle: Text(task.scheduledDate.iso),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: _submitting
                        ? null
                        : (checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedIds.add(task.id);
                              } else {
                                _selectedIds.remove(task.id);
                              }
                            });
                          },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _selectedIds.isEmpty || _submitting ? null : _discardSelected,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                  child: const Text('Descartar'),
                ),
                OutlinedButton(
                  onPressed: _selectedIds.isEmpty || _submitting
                      ? null
                      : () => _moveToDate(tomorrow: true),
                  child: const Text('Mover a mañana'),
                ),
                FilledButton(
                  onPressed: _selectedIds.isEmpty || _submitting
                      ? null
                      : () => _moveToDate(tomorrow: false),
                  child: const Text('Mover a hoy'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
