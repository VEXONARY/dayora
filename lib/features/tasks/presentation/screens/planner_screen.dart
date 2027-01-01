import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/app/router/app_routes.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/core/widgets/empty_state_view.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:dayora/features/tasks/presentation/widgets/task_form_sheet.dart';
import 'package:dayora/features/tasks/presentation/widgets/task_tile.dart';

class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayDateProvider);
    final tomorrow = today.addDays(1);
    final selectedDate = ref.watch(selectedPlannerDateProvider);
    final tasksAsync = ref.watch(tasksForDateProvider(selectedDate));
    final categoriesAsync = ref.watch(categoriesProvider);
    final categoriesById = <String, Category>{
      for (final c in categoriesAsync.value ?? const <Category>[]) c.id: c,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planificar'),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(selectedPlannerDateProvider.notifier).selectTomorrow();
            },
            icon: const Icon(Icons.bolt, size: 18),
            label: const Text('Mañana'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl + AppSpacing.lg),
        children: [
          CalendarDatePicker(
            initialDate: selectedDate.toDateTime(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2040),
            onDateChanged: (picked) {
              ref
                  .read(selectedPlannerDateProvider.notifier)
                  .select(LocalDate.fromDateTime(picked));
            },
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.sm,
              AppSpacing.pagePadding,
              AppSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate.isSameDay(today)
                      ? 'Hoy · ${selectedDate.iso}'
                      : selectedDate.isSameDay(tomorrow)
                          ? 'Mañana · ${selectedDate.iso}'
                          : selectedDate.iso,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                TextButton.icon(
                  onPressed: () => TaskFormSheet.show(
                    context,
                    initialDate: selectedDate,
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Agregar'),
                ),
              ],
            ),
          ),
          tasksAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => EmptyStateView(
              icon: Icons.error_outline,
              title: 'No se pudieron cargar las tareas',
              message: '$error',
            ),
            data: (tasks) {
              final visible = tasks.where((t) => !t.isDiscarded).toList();
              if (visible.isEmpty) {
                return EmptyStateView(
                  icon: Icons.event_available_outlined,
                  title: 'Día despejado',
                  message: 'No hay tareas planificadas para esta fecha.',
                  actionLabel: 'Planificar tarea',
                  onAction: () => TaskFormSheet.show(
                    context,
                    initialDate: selectedDate,
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Column(
                  children: [
                    for (final task in visible)
                      TaskTile(
                        task: task,
                        categoryLabel: task.categoryId != null
                            ? categoriesById[task.categoryId!]?.name
                            : null,
                        categoryColor: task.categoryId != null &&
                                categoriesById[task.categoryId!] != null
                            ? Color(categoriesById[task.categoryId!]!.colorArgb)
                            : null,
                        onToggle: (completed) {
                          ref.read(tasksActionsProvider).toggleTaskCompletion(
                                taskId: task.id,
                                completed: completed,
                              );
                        },
                        onTap: () =>
                            context.push(AppRoutes.taskDetailPath(task.id)),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => TaskFormSheet.show(
          context,
          initialDate: selectedDate,
        ),
        tooltip: 'Nueva tarea',
        child: const Icon(Icons.add),
      ),
    );
  }
}
