import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/core/widgets/confirm_action_dialog.dart';
import 'package:dayora/core/widgets/empty_state_view.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/widgets/checklist_editor.dart';
import 'package:dayora/features/tasks/presentation/widgets/task_form_sheet.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _deleteTask(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Eliminar tarea',
      message: 'Esta acción eliminará la tarea y su checklist.',
      confirmLabel: 'Eliminar',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(tasksActionsProvider).deleteTask(taskId);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskByIdProvider(taskId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de tarea'),
        actions: [
          if (taskAsync.value != null) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final task = taskAsync.value!;
                await TaskFormSheet.show(
                  context,
                  initialDate: task.scheduledDate,
                  existingTask: task,
                );
                ref.invalidate(taskByIdProvider(taskId));
              },
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteTask(context, ref),
            ),
          ],
        ],
      ),
      body: taskAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyStateView(
          icon: Icons.error_outline,
          title: 'Error cargando la tarea',
          message: '$error',
        ),
        data: (task) {
          if (task == null) {
            return const EmptyStateView(
              icon: Icons.search_off,
              title: 'Tarea no encontrada',
              message: 'Es posible que haya sido eliminada.',
            );
          }

          final theme = Theme.of(context);
          final priorityLabel = switch (task.priority) {
            TaskPriority.high => 'Alta',
            TaskPriority.medium => 'Media',
            TaskPriority.low => 'Baja',
          };

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: task.isCompleted,
                    onChanged: (value) async {
                      if (value == null) return;
                      await ref.read(tasksActionsProvider).toggleTaskCompletion(
                            taskId: task.id,
                            completed: value,
                          );
                      ref.invalidate(taskByIdProvider(taskId));
                    },
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      task.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  Chip(
                    avatar: const Icon(Icons.calendar_today, size: 16),
                    label: Text(task.scheduledDate.iso),
                  ),
                  if (task.scheduledTime != null)
                    Chip(
                      avatar: const Icon(Icons.schedule, size: 16),
                      label: Text(task.scheduledTime!.formatted),
                    ),
                  if (task.durationMinutes != null)
                    Chip(
                      avatar: const Icon(Icons.timer_outlined, size: 16),
                      label: Text('${task.durationMinutes} min'),
                    ),
                  Chip(
                    avatar: const Icon(Icons.flag_outlined, size: 16),
                    label: Text('Prioridad $priorityLabel'),
                  ),
                ],
              ),
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text('Notas', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(task.description!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.lg),
              ChecklistEditor(taskId: task.id),
            ],
          );
        },
      ),
    );
  }
}
