import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class RemindersDao {
  RemindersDao(this.db);

  final AppDatabase db;

  Future<ReminderRow?> getById(String id) {
    return (db.select(db.reminders)..where((r) => r.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertReminder(RemindersCompanion entry) {
    return db.into(db.reminders).insertOnConflictUpdate(entry);
  }

  Stream<List<ReminderRow>> watchByTarget({
    required String targetType,
    required String targetId,
  }) {
    return (db.select(db.reminders)
          ..where(
            (r) => r.targetType.equals(targetType) & r.targetId.equals(targetId),
          )
          ..orderBy([(r) => OrderingTerm.asc(r.scheduledEpochMs)]))
        .watch();
  }

  /// Marks all scheduled reminders for the given target as cancelled.
  /// Returns the number of updated rows.
  Future<int> cancelByTarget({
    required String targetType,
    required String targetId,
    required int updatedAtEpochMs,
  }) {
    return (db.update(db.reminders)
          ..where(
            (r) =>
                r.targetType.equals(targetType) &
                r.targetId.equals(targetId) &
                r.status.equals('scheduled'),
          ))
        .write(
      RemindersCompanion(
        status: const Value('cancelled'),
        updatedAt: Value(updatedAtEpochMs),
      ),
    );
  }

  /// Lists scheduled reminders whose trigger instant is strictly after [nowEpochMs].
  Future<List<ReminderRow>> listPendingScheduledAfter(int nowEpochMs) {
    return (db.select(db.reminders)
          ..where(
            (r) =>
                r.status.equals('scheduled') &
                r.scheduledEpochMs.isBiggerThanValue(nowEpochMs),
          )
          ..orderBy([(r) => OrderingTerm.asc(r.scheduledEpochMs)]))
        .get();
  }
}
