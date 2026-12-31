import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';

class CreateTask {
  const CreateTask({required this.repository, required this.clock});

  final TaskRepository repository;
  final Clock clock;

  Future<Result<Task, AppFailure>> call({
    required String id,
    required String title,
    required LocalDate scheduledDate,
    String? description,
    LocalTimeOfDay? scheduledTime,
    int? durationMinutes,
    TaskPriority priority = TaskPriority.medium,
    String? categoryId,
    String? sourceRoutineId,
    int sortOrder = 0,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return const FailureResult(
        ValidationFailure('Task title cannot be empty'),
      );
    }
    if (durationMinutes != null && durationMinutes <= 0) {
      return const FailureResult(
        ValidationFailure('Task duration must be positive'),
      );
    }

    final nowMs = clock.now().toUtc().millisecondsSinceEpoch;
    final task = Task(
      id: id,
      title: trimmedTitle,
      description: description?.trim().isEmpty == true
          ? null
          : description?.trim(),
      scheduledDate: scheduledDate,
      scheduledTime: scheduledTime,
      durationMinutes: durationMinutes,
      priority: priority,
      categoryId: categoryId,
      sourceRoutineId: sourceRoutineId,
      sortOrder: sortOrder,
      createdAtEpochMs: nowMs,
      updatedAtEpochMs: nowMs,
    );

    final saved = await repository.saveTask(task);
    return saved.when(
      success: (_) => Success(task),
      failure: FailureResult.new,
    );
  }
}

class UpdateTask {
  const UpdateTask({required this.repository, required this.clock});

  final TaskRepository repository;
  final Clock clock;

  Future<Result<Task, AppFailure>> call(Task task) async {
    final trimmedTitle = task.title.trim();
    if (trimmedTitle.isEmpty) {
      return const FailureResult(
        ValidationFailure('Task title cannot be empty'),
      );
    }
    if (task.durationMinutes != null && task.durationMinutes! <= 0) {
      return const FailureResult(
        ValidationFailure('Task duration must be positive'),
      );
    }

    final updated = task.copyWith(
      title: trimmedTitle,
      updatedAtEpochMs: clock.now().toUtc().millisecondsSinceEpoch,
    );

    final saved = await repository.saveTask(updated);
    return saved.when(
      success: (_) => Success(updated),
      failure: FailureResult.new,
    );
  }
}

class DeleteTask {
  const DeleteTask(this.repository);

  final TaskRepository repository;

  Future<Result<void, AppFailure>> call(String taskId) {
    return repository.deleteTask(taskId);
  }
}

class ToggleTaskCompletion {
  const ToggleTaskCompletion({required this.repository, required this.clock});

  final TaskRepository repository;
  final Clock clock;

  Future<Result<Task, AppFailure>> call({
    required String taskId,
    required bool completed,
  }) {
    return repository.toggleTaskCompletion(
      taskId: taskId,
      completed: completed,
      updatedAtEpochMs: clock.now().toUtc().millisecondsSinceEpoch,
    );
  }
}

class ToggleChecklistItem {
  const ToggleChecklistItem(this.repository);

  final TaskRepository repository;

  Future<Result<void, AppFailure>> call({
    required String itemId,
    required bool isCompleted,
  }) {
    return repository.toggleChecklistItem(
      itemId: itemId,
      isCompleted: isCompleted,
    );
  }
}
