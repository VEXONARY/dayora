import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/checklist_item.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';

abstract interface class TaskRepository {
  Stream<List<Task>> watchTasksByDate(LocalDate date);

  Stream<List<Task>> watchOverdueTasks(LocalDate today);

  Future<Result<Task?, AppFailure>> getById(String id);

  Future<Result<void, AppFailure>> saveTask(Task task);

  Future<Result<void, AppFailure>> deleteTask(String id);

  Future<Result<Task, AppFailure>> toggleTaskCompletion({
    required String taskId,
    required bool completed,
    required int updatedAtEpochMs,
  });

  Stream<List<ChecklistItem>> watchChecklistForTask(String taskId);

  Future<Result<void, AppFailure>> saveChecklistItem(ChecklistItem item);

  Future<Result<void, AppFailure>> toggleChecklistItem({
    required String itemId,
    required bool isCompleted,
  });

  Future<Result<int, AppFailure>> rescheduleTasksBatch({
    required List<String> taskIds,
    required LocalDate newDate,
    required int updatedAtEpochMs,
  });

  Future<Result<int, AppFailure>> discardTasksBatch({
    required List<String> taskIds,
    required int updatedAtEpochMs,
  });

  Stream<List<Category>> watchCategories();

  Future<Result<void, AppFailure>> saveCategory(Category category);
}
