import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/router/app_routes.dart';
import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/core/widgets/empty_state_view.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/widgets/task_tile.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    super.key,
    this.onAddTask,
    this.overdueSection,
  });

  final VoidCallback? onAddTask;
  final Widget? overdueSection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayDateProvider);
    final tasksAsync = ref.watch(todayTasksProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final categoriesById = <String, Category>{
      for (final c in categoriesAsync.value ?? const <Category>[]) c.id: c,
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hoy'),
            Text(
              today.iso,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyStateView(
          icon: Icons.error_outline,
          title: 'No se pudieron cargar tus tareas',
          message: '$error',
        ),
        data: (tasks) {
          final visibleTasks = tasks.where((t) => !t.isDiscarded).toList();
          final completedCount = visibleTasks.where((t) => t.isCompleted).length;

          final timedTasks = visibleTasks
              .where((t) => t.isTimed)
              .toList()
            ..sort(
              (a, b) => a.scheduledTime!.compareTo(b.scheduledTime!),
            );
          final untimedTasks = visibleTasks
              .where((t) => !t.isTimed)
              .toList()
            ..sort((a, b) {
              final prio = b.priority.weight.compareTo(a.priority.weight);
              if (prio != 0) return prio;
              return a.sortOrder.compareTo(b.sortOrder);
            });

          if (visibleTasks.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                ?overdueSection,
                SizedBox(
                  height: 360,
                  child: EmptyStateView(
                    icon: Icons.wb_sunny_outlined,
                    title: 'Sin tareas para hoy',
                    message: 'Agrega tu primera tarea para organizar el día.',
                    actionLabel: onAddTask != null ? 'Nueva tarea' : null,
                    onAction: onAddTask,
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.xs,
              AppSpacing.pagePadding,
              AppSpacing.xxl + AppSpacing.lg,
            ),
            children: [
              ?overdueSection,
              _ProgressSummaryCard(
                completed: completedCount,
                total: visibleTasks.length,
              ),
              const SizedBox(height: AppSpacing.md),
              if (timedTasks.isNotEmpty) ...[
                _SectionHeader(
                  title: 'Con hora',
                  count: timedTasks.length,
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final task in timedTasks)
                  _buildTile(context, ref, task, categoriesById),
                const SizedBox(height: AppSpacing.md),
              ],
              if (untimedTasks.isNotEmpty) ...[
                _SectionHeader(
                  title: 'Sin hora',
                  count: untimedTasks.length,
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final task in untimedTasks)
                  _buildTile(context, ref, task, categoriesById),
              ],
            ],
          );
        },
      ),
      floatingActionButton: onAddTask == null
          ? null
          : FloatingActionButton(
              onPressed: onAddTask,
              tooltip: 'Nueva tarea',
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _buildTile(
    BuildContext context,
    WidgetRef ref,
    Task task,
    Map<String, Category> categoriesById,
  ) {
    final category =
        task.categoryId != null ? categoriesById[task.categoryId!] : null;
    return TaskTile(
      task: task,
      categoryLabel: category?.name,
      categoryColor: category != null ? Color(category.colorArgb) : null,
      onToggle: (completed) {
        ref.read(tasksActionsProvider).toggleTaskCompletion(
              taskId: task.id,
              completed: completed,
            );
      },
      onTap: () => context.push(AppRoutes.taskDetailPath(task.id)),
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  const _ProgressSummaryCard({
    required this.completed,
    required this.total,
  });

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = total == 0 ? 0.0 : completed / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tareas de hoy', style: theme.textTheme.titleSmall),
                Text(
                  '$completed/$total',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(width: AppSpacing.xs),
        Text(
          '($count)',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
