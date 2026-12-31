import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class ExerciseRangeSummary {
  const ExerciseRangeSummary({
    required this.totalEntries,
    required this.totalPlannedMinutes,
    required this.totalActualMinutes,
    required this.totalSets,
    required this.totalReps,
  });

  final int totalEntries;
  final int totalPlannedMinutes;
  final int totalActualMinutes;
  final int totalSets;
  final int totalReps;
}

class ExerciseDao {
  ExerciseDao(this.db);

  final AppDatabase db;

  Future<ExerciseEntryRow?> getById(String id) {
    return (db.select(db.exerciseEntries)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertExerciseEntry(ExerciseEntriesCompanion entry) {
    return db.into(db.exerciseEntries).insertOnConflictUpdate(entry);
  }

  Future<void> deleteExerciseEntry(String id) {
    return (db.delete(db.exerciseEntries)..where((e) => e.id.equals(id))).go();
  }

  Stream<List<ExerciseEntryRow>> watchByDate(String dateKey) {
    return (db.select(db.exerciseEntries)
          ..where((e) => e.dateKey.equals(dateKey)))
        .watch();
  }

  Stream<List<ExerciseEntryRow>> watchByTask(String taskId) {
    return (db.select(db.exerciseEntries)
          ..where((e) => e.taskId.equals(taskId)))
        .watch();
  }

  /// Watches aggregated exercise totals across inclusive `[startDateKey, endDateKey]`.
  Stream<ExerciseRangeSummary> watchSummaryByRange({
    required String startDateKey,
    required String endDateKey,
  }) {
    final query = db.select(db.exerciseEntries)
      ..where(
        (e) =>
            e.dateKey.isBiggerOrEqualValue(startDateKey) &
            e.dateKey.isSmallerOrEqualValue(endDateKey),
      );

    return query.watch().map((rows) {
      var planned = 0;
      var actual = 0;
      var sets = 0;
      var reps = 0;
      for (final row in rows) {
        planned += row.plannedDurationMinutes ?? 0;
        actual += row.actualDurationMinutes ?? 0;
        sets += row.sets ?? 0;
        reps += row.reps ?? 0;
      }
      return ExerciseRangeSummary(
        totalEntries: rows.length,
        totalPlannedMinutes: planned,
        totalActualMinutes: actual,
        totalSets: sets,
        totalReps: reps,
      );
    });
  }
}
