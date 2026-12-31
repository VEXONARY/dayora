import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/database/daos/tasks_dao.dart';
import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/data/mappers/task_mappers.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/checklist_item.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryDrift implements TaskRepository {
  TaskRepositoryDrift(this._dao);

  final TasksDao _dao;

  AppDatabase get _db => _dao.db;

  @override
  Stream<List<Task>> watchTasksByDate(LocalDate date) {
    return _dao
        .watchByDate(date.iso)
        .map((rows) => rows.map(taskFromRow).toList());
  }

  @override
  Stream<List<Task>> watchOverdueTasks(LocalDate today) {
    return _dao
        .watchOverdueBefore(today.iso)
        .map((rows) => rows.map(taskFromRow).toList());
  }

  @override
  Future<Result<Task?, AppFailure>> getById(String id) async {
    try {
      final row = await _dao.getById(id);
      return Success(row != null ? taskFromRow(row) : null);
    } catch (e) {
      return FailureResult(StorageFailure('Failed to load task $id', cause: e));
    }
  }

  @override
  Future<Result<void, AppFailure>> saveTask(Task task) async {
    try {
      await _dao.upsertTask(taskToCompanion(task));
      return const Success(null);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to save task ${task.id}', cause: e),
      );
    }
  }

  @override
  Future<Result<void, AppFailure>> deleteTask(String id) async {
    try {
      await _dao.deleteTask(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to delete task $id', cause: e),
      );
    }
  }

  @override
  Future<Result<Task, AppFailure>> toggleTaskCompletion({
    required String taskId,
    required bool completed,
    required int updatedAtEpochMs,
  }) async {
    try {
      final row = await _dao.toggleTaskCompletionAtomic(
        taskId: taskId,
        completed: completed,
        updatedAtEpochMs: updatedAtEpochMs,
        completedAtEpochMs: completed ? updatedAtEpochMs : null,
      );
      if (row == null) {
        return FailureResult(NotFoundFailure('Task $taskId not found'));
      }
      return Success(taskFromRow(row));
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to toggle task $taskId', cause: e),
      );
    }
  }

  @override
  Stream<List<ChecklistItem>> watchChecklistForTask(String taskId) {
    return _dao
        .watchChecklistForTask(taskId)
        .map((rows) => rows.map(checklistItemFromRow).toList());
  }

  @override
  Future<Result<void, AppFailure>> saveChecklistItem(ChecklistItem item) async {
    try {
      await _dao.upsertChecklistItem(checklistItemToCompanion(item));
      return const Success(null);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to save checklist item ${item.id}', cause: e),
      );
    }
  }

  @override
  Future<Result<void, AppFailure>> toggleChecklistItem({
    required String itemId,
    required bool isCompleted,
  }) async {
    try {
      await _dao.toggleChecklistItemAtomic(
        itemId: itemId,
        isCompleted: isCompleted,
      );
      return const Success(null);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to toggle checklist item $itemId', cause: e),
      );
    }
  }

  @override
  Future<Result<int, AppFailure>> rescheduleTasksBatch({
    required List<String> taskIds,
    required LocalDate newDate,
    required int updatedAtEpochMs,
  }) async {
    try {
      final count = await _dao.reprogramTasksBatch(
        taskIds: taskIds,
        newDateKey: newDate.iso,
        updatedAtEpochMs: updatedAtEpochMs,
      );
      return Success(count);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to reschedule tasks', cause: e),
      );
    }
  }

  @override
  Future<Result<int, AppFailure>> discardTasksBatch({
    required List<String> taskIds,
    required int updatedAtEpochMs,
  }) async {
    try {
      final count = await _dao.discardTasksBatch(
        taskIds: taskIds,
        updatedAtEpochMs: updatedAtEpochMs,
      );
      return Success(count);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to discard tasks', cause: e),
      );
    }
  }

  @override
  Stream<List<Category>> watchCategories() {
    return (_db.select(_db.categories)
          ..where((c) => c.isArchived.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.name)]))
        .watch()
        .map((rows) => rows.map(categoryFromRow).toList());
  }

  @override
  Future<Result<void, AppFailure>> saveCategory(Category category) async {
    try {
      await _db
          .into(_db.categories)
          .insertOnConflictUpdate(categoryToCompanion(category));
      return const Success(null);
    } catch (e) {
      return FailureResult(
        StorageFailure('Failed to save category ${category.id}', cause: e),
      );
    }
  }
}
