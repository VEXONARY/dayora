import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class RoutinesDao {
  RoutinesDao(this.db);

  final AppDatabase db;

  Stream<List<RoutineRow>> watchActiveRoutines() {
    return (db.select(db.routines)
          ..where((r) => r.status.equals('active'))
          ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
        .watch();
  }

  Future<RoutineRow?> getById(String id) {
    return (db.select(db.routines)..where((r) => r.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertRoutine(RoutinesCompanion entry) {
    return db.into(db.routines).insertOnConflictUpdate(entry);
  }

  Future<void> deleteRoutine(String id) {
    return (db.delete(db.routines)..where((r) => r.id.equals(id))).go();
  }

  Stream<List<RoutineItemRow>> watchItemsForRoutine(String routineId) {
    return (db.select(db.routineItems)
          ..where((i) => i.routineId.equals(routineId))
          ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
        .watch();
  }

  Future<List<RoutineItemRow>> getItemsForRoutine(String routineId) {
    return (db.select(db.routineItems)
          ..where((i) => i.routineId.equals(routineId))
          ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
        .get();
  }

  Future<void> upsertRoutineItem(RoutineItemsCompanion entry) {
    return db.into(db.routineItems).insertOnConflictUpdate(entry);
  }

  Future<void> deleteRoutineItem(String id) {
    return (db.delete(db.routineItems)..where((i) => i.id.equals(id))).go();
  }

  /// Checks whether any task generated from [routineId] already exists on [dateKey].
  /// Used to prevent duplicate routine applications on the same logical day.
  Future<bool> existsRoutineForDate({
    required String routineId,
    required String dateKey,
  }) async {
    final row = await (db.select(db.tasks)
          ..where(
            (t) =>
                t.sourceRoutineId.equals(routineId) &
                t.scheduledDate.equals(dateKey),
          )
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// Atomically inserts generated tasks and their linked exercise entries.
  Future<void> applyRoutineTransaction({
    required List<TasksCompanion> tasks,
    required List<ExerciseEntriesCompanion> exerciseEntries,
  }) {
    return db.transaction(() async {
      for (final task in tasks) {
        await db.into(db.tasks).insert(task);
      }
      for (final entry in exerciseEntries) {
        await db.into(db.exerciseEntries).insert(entry);
      }
    });
  }
}
