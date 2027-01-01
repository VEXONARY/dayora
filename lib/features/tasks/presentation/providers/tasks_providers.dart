import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:dayora/app/di/app_providers.dart';
import 'package:dayora/core/database/daos/tasks_dao.dart';
import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:dayora/features/tasks/data/repositories/task_repository_drift.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/checklist_item.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';
import 'package:dayora/features/tasks/domain/services/time_conflict_detector.dart';
import 'package:dayora/features/tasks/domain/use_cases/overdue_tasks_use_cases.dart';
import 'package:dayora/features/tasks/domain/use_cases/task_crud_use_cases.dart';

const _uuid = Uuid();

final tasksDaoProvider = Provider<TasksDao>((ref) {
  return TasksDao(ref.watch(appDatabaseProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryDrift(ref.watch(tasksDaoProvider));
});

final timeConflictDetectorProvider = Provider<TimeConflictDetector>((ref) {
  return const TimeConflictDetector();
});

final createTaskUseCaseProvider = Provider<CreateTask>((ref) {
  return CreateTask(
    repository: ref.watch(taskRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final updateTaskUseCaseProvider = Provider<UpdateTask>((ref) {
  return UpdateTask(
    repository: ref.watch(taskRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final deleteTaskUseCaseProvider = Provider<DeleteTask>((ref) {
  return DeleteTask(ref.watch(taskRepositoryProvider));
});

final toggleTaskCompletionUseCaseProvider =
    Provider<ToggleTaskCompletion>((ref) {
  return ToggleTaskCompletion(
    repository: ref.watch(taskRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final toggleChecklistItemUseCaseProvider = Provider<ToggleChecklistItem>((ref) {
  return ToggleChecklistItem(ref.watch(taskRepositoryProvider));
});

final watchOverdueTasksUseCaseProvider = Provider<WatchOverdueTasks>((ref) {
  return WatchOverdueTasks(
    repository: ref.watch(taskRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final rescheduleOverdueTasksUseCaseProvider =
    Provider<RescheduleOverdueTasks>((ref) {
  return RescheduleOverdueTasks(
    repository: ref.watch(taskRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final discardOverdueTasksUseCaseProvider = Provider<DiscardOverdueTasks>((ref) {
  return DiscardOverdueTasks(
    repository: ref.watch(taskRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final todayDateProvider = Provider<LocalDate>((ref) {
  return ref.watch(clockProvider).today();
});

class SelectedPlannerDateNotifier extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.watch(todayDateProvider);

  void select(LocalDate date) => state = date;

  void selectTomorrow() {
    state = ref.read(todayDateProvider).addDays(1);
  }
}

final selectedPlannerDateProvider =
    NotifierProvider<SelectedPlannerDateNotifier, LocalDate>(
  SelectedPlannerDateNotifier.new,
);

final tasksForDateProvider =
    StreamProvider.family<List<Task>, LocalDate>((ref, date) {
  return ref.watch(taskRepositoryProvider).watchTasksByDate(date);
});

final todayTasksProvider = StreamProvider<List<Task>>((ref) {
  final today = ref.watch(todayDateProvider);
  return ref.watch(taskRepositoryProvider).watchTasksByDate(today);
});

final overdueTasksProvider = StreamProvider<List<Task>>((ref) {
  final today = ref.watch(todayDateProvider);
  return ref.watch(watchOverdueTasksUseCaseProvider)(today: today);
});

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(taskRepositoryProvider).watchCategories();
});

final taskChecklistProvider =
    StreamProvider.family<List<ChecklistItem>, String>((ref, taskId) {
  return ref.watch(taskRepositoryProvider).watchChecklistForTask(taskId);
});

final taskByIdProvider =
    FutureProvider.family<Task?, String>((ref, taskId) async {
  final result = await ref.watch(taskRepositoryProvider).getById(taskId);
  return result.valueOrNull;
});

class TasksActions {
  const TasksActions(this._ref);

  final Ref _ref;

  Future<Result<Task, AppFailure>> createTask({
    required String title,
    required LocalDate scheduledDate,
    String? description,
    LocalTimeOfDay? scheduledTime,
    int? durationMinutes,
    TaskPriority priority = TaskPriority.medium,
    String? categoryId,
  }) {
    return _ref.read(createTaskUseCaseProvider)(
      id: _uuid.v4(),
      title: title,
      description: description,
      scheduledDate: scheduledDate,
      scheduledTime: scheduledTime,
      durationMinutes: durationMinutes,
      priority: priority,
      categoryId: categoryId,
    );
  }

  Future<Result<Task, AppFailure>> updateTask(Task task) {
    return _ref.read(updateTaskUseCaseProvider)(task);
  }

  Future<Result<void, AppFailure>> deleteTask(String taskId) {
    return _ref.read(deleteTaskUseCaseProvider)(taskId);
  }

  Future<Result<Task, AppFailure>> toggleTaskCompletion({
    required String taskId,
    required bool completed,
  }) {
    return _ref.read(toggleTaskCompletionUseCaseProvider)(
      taskId: taskId,
      completed: completed,
    );
  }

  Future<Result<void, AppFailure>> addChecklistItem({
    required String taskId,
    required String title,
    required int sortOrder,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const FailureResult(ValidationFailure('Checklist item cannot be empty')),
      );
    }
    return _ref.read(taskRepositoryProvider).saveChecklistItem(
          ChecklistItem(
            id: _uuid.v4(),
            taskId: taskId,
            title: trimmed,
            sortOrder: sortOrder,
          ),
        );
  }

  Future<Result<void, AppFailure>> toggleChecklistItem({
    required String itemId,
    required bool isCompleted,
  }) {
    return _ref.read(toggleChecklistItemUseCaseProvider)(
      itemId: itemId,
      isCompleted: isCompleted,
    );
  }

  Future<Result<int, AppFailure>> rescheduleOverdue({
    required List<String> taskIds,
    required LocalDate targetDate,
  }) {
    return _ref.read(rescheduleOverdueTasksUseCaseProvider)(
      taskIds: taskIds,
      targetDate: targetDate,
    );
  }

  Future<Result<int, AppFailure>> discardOverdue({
    required List<String> taskIds,
  }) {
    return _ref.read(discardOverdueTasksUseCaseProvider)(taskIds: taskIds);
  }
}

final tasksActionsProvider = Provider<TasksActions>(TasksActions.new);
