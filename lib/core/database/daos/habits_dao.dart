import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class HabitsDao {
  HabitsDao(this.db);

  final AppDatabase db;

  Stream<List<HabitRow>> watchActiveHabits() {
    return (db.select(db.habits)
          ..where((h) => h.status.equals('active'))
          ..orderBy([(h) => OrderingTerm.asc(h.createdAt)]))
        .watch();
  }

  Future<HabitRow?> getById(String id) {
    return (db.select(db.habits)..where((h) => h.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertHabit(HabitsCompanion entry) {
    return db.into(db.habits).insertOnConflictUpdate(entry);
  }

  /// Inserts or updates a daily entry using UNIQUE(habit_id, date_key).
  /// This keeps one record per habit/day (no duplicates).
  Future<void> upsertHabitEntry(HabitEntriesCompanion entry) async {
    final habitId = entry.habitId.value;
    final dateKey = entry.dateKey.value;
    final existing = await getEntryForDay(habitId: habitId, dateKey: dateKey);
    if (existing == null) {
      await db.into(db.habitEntries).insert(entry);
      return;
    }
    await (db.update(db.habitEntries)
          ..where((e) => e.habitId.equals(habitId) & e.dateKey.equals(dateKey)))
        .write(
      HabitEntriesCompanion(
        value: entry.value.present ? entry.value : Value(existing.value),
        isCompleted: entry.isCompleted.present
            ? entry.isCompleted
            : Value(existing.isCompleted),
        updatedAt: entry.updatedAt.present
            ? entry.updatedAt
            : Value(existing.updatedAt),
      ),
    );
  }

  Stream<List<HabitEntryRow>> watchEntriesForDate(String dateKey) {
    return (db.select(db.habitEntries)
          ..where((e) => e.dateKey.equals(dateKey)))
        .watch();
  }

  Stream<List<HabitEntryRow>> watchHistory(String habitId) {
    return (db.select(db.habitEntries)
          ..where((e) => e.habitId.equals(habitId))
          ..orderBy([(e) => OrderingTerm.desc(e.dateKey)]))
        .watch();
  }

  Future<HabitEntryRow?> getEntryForDay({
    required String habitId,
    required String dateKey,
  }) {
    return (db.select(db.habitEntries)
          ..where(
            (e) => e.habitId.equals(habitId) & e.dateKey.equals(dateKey),
          ))
        .getSingleOrNull();
  }
}
