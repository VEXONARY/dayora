import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class TasksDao {
  TasksDao(this.db);

  final AppDatabase db;

  Stream<List<TaskRow>> watchByDate(String dateKey) {
    final query = (db.select(db.tasks)
          ..where((t) => t.scheduledDate.equals(dateKey))
          ..orderBy([
            (t) => OrderingTerm.asc(t.scheduledMinutes),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
    return query;
  }

  Stream<List<TaskRow>> watchOverdueBefore(String todayKey) {
    final query = (db.select(db.tasks)
          ..where(
            (t) =>
                t.scheduledDate.isSmallerThanValue(todayKey) &
                t.status.equals('pending'),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.scheduledDate),
            (t) => OrderingTerm.asc(t.scheduledMinutes),
            (t) => OrderingTerm.asc(t.sortOrder),
          ]))
        .watch();
    return query;
  }

  Future<TaskRow?> getById(String id) {
    return (db.select(db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertTask(TasksCompanion entry) {
    return db.into(db.tasks).insertOnConflictUpdate(entry);
  }

  Future<void> deleteTask(String id) {
    return (db.delete(db.tasks)..where((t) => t.id.equals(id))).go();
  }

  /// Toggles a task completion atomically and updates timestamp fields.
  /// Returns the updated row, or null if task did not exist.
  Future<TaskRow?> toggleTaskCompletionAtomic({
    required String taskId,
    required bool completed,
    required int updatedAtEpochMs,
    int? completedAtEpochMs,
  }) {
    return db.transaction(() async {
      final existing = await (db.select(db.tasks)
            ..where((t) => t.id.equals(taskId)))
          .getSingleOrNull();
      if (existing == null) return null;

      final status = completed ? 'completed' : 'pending';
      final completedAt = completed ? (completedAtEpochMs ?? updatedAtEpochMs) : null;

      await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          status: Value(status),
          completedAt: Value(completedAt),
          updatedAt: Value(updatedAtEpochMs),
        ),
      );

      return (db.select(db.tasks)..where((t) => t.id.equals(taskId)))
          .getSingleOrNull();
    });
  }

  Future<void> toggleChecklistItemAtomic({
    required String itemId,
    required bool isCompleted,
  }) {
    return db.transaction(() async {
      await (db.update(db.checklistItems)
            ..where((i) => i.id.equals(itemId)))
          .write(ChecklistItemsCompanion(isCompleted: Value(isCompleted)));
    });
  }

  Future<void> upsertChecklistItem(ChecklistItemsCompanion entry) {
    return db.into(db.checklistItems).insertOnConflictUpdate(entry);
  }

  Stream<List<ChecklistItemRow>> watchChecklistForTask(String taskId) {
    return (db.select(db.checklistItems)
          ..where((i) => i.taskId.equals(taskId))
          ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
        .watch();
  }

  /// Reprograms pending tasks to a new logical date atomically.
  /// Completed/discarded tasks are intentionally not moved.
  Future<int> reprogramTasksBatch({
    required List<String> taskIds,
    required String newDateKey,
    required int updatedAtEpochMs,
  }) {
    if (taskIds.isEmpty) return Future.value(0);
    return db.transaction(() async {
      return (db.update(db.tasks)
            ..where(
              (t) => t.id.isIn(taskIds) & t.status.equals('pending'),
            ))
          .write(
        TasksCompanion(
          scheduledDate: Value(newDateKey),
          updatedAt: Value(updatedAtEpochMs),
        ),
      );
    });
  }

  Future<int> discardTasksBatch({
    required List<String> taskIds,
    required int updatedAtEpochMs,
  }) {
    if (taskIds.isEmpty) return Future.value(0);
    return db.transaction(() async {
      return (db.update(db.tasks)
            ..where(
              (t) => t.id.isIn(taskIds) & t.status.equals('pending'),
            ))
          .write(
        TasksCompanion(
          status: const Value('discarded'),
          updatedAt: Value(updatedAtEpochMs),
        ),
      );
    });
  }
}
