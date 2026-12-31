import 'package:dayora/core/database/app_database.dart';

/// Full snapshot payload matching the versioned JSON backup data block.
class BackupPayload {
  const BackupPayload({
    required this.categories,
    required this.tasks,
    required this.checklistItems,
    required this.habits,
    required this.habitEntries,
    required this.routines,
    required this.routineItems,
    required this.exerciseEntries,
    required this.reminders,
    required this.widgetConfigs,
  });

  final List<CategoryRow> categories;
  final List<TaskRow> tasks;
  final List<ChecklistItemRow> checklistItems;
  final List<HabitRow> habits;
  final List<HabitEntryRow> habitEntries;
  final List<RoutineRow> routines;
  final List<RoutineItemRow> routineItems;
  final List<ExerciseEntryRow> exerciseEntries;
  final List<ReminderRow> reminders;
  final List<WidgetConfigRow> widgetConfigs;
}

class BackupDao {
  BackupDao(this.db);

  final AppDatabase db;

  /// Exports all user-data tables consistently within a single transaction.
  Future<BackupPayload> exportAllData() {
    return db.transaction(() async {
      final categories = await db.select(db.categories).get();
      final tasks = await db.select(db.tasks).get();
      final checklistItems = await db.select(db.checklistItems).get();
      final habits = await db.select(db.habits).get();
      final habitEntries = await db.select(db.habitEntries).get();
      final routines = await db.select(db.routines).get();
      final routineItems = await db.select(db.routineItems).get();
      final exerciseEntries = await db.select(db.exerciseEntries).get();
      final reminders = await db.select(db.reminders).get();
      final widgetConfigs = await db.select(db.widgetConfigs).get();

      return BackupPayload(
        categories: categories,
        tasks: tasks,
        checklistItems: checklistItems,
        habits: habits,
        habitEntries: habitEntries,
        routines: routines,
        routineItems: routineItems,
        exerciseEntries: exerciseEntries,
        reminders: reminders,
        widgetConfigs: widgetConfigs,
      );
    });
  }

  /// Replaces all local data atomically inside a single SQLite transaction.
  /// Any error (such as FK or unique violation) rolls back all changes,
  /// preserving the previous database state.
  Future<void> replaceAllDataInTransaction(BackupPayload payload) {
    return db.transaction(() async {
      // Delete children before parents to satisfy foreign key constraints.
      await db.delete(db.widgetConfigs).go();
      await db.delete(db.reminders).go();
      await db.delete(db.exerciseEntries).go();
      await db.delete(db.routineItems).go();
      await db.delete(db.routines).go();
      await db.delete(db.habitEntries).go();
      await db.delete(db.habits).go();
      await db.delete(db.checklistItems).go();
      await db.delete(db.tasks).go();
      await db.delete(db.categories).go();

      // Insert parents before children.
      await db.batch((batch) {
        batch.insertAll(db.categories, payload.categories);
        batch.insertAll(db.tasks, payload.tasks);
        batch.insertAll(db.checklistItems, payload.checklistItems);
        batch.insertAll(db.habits, payload.habits);
        batch.insertAll(db.habitEntries, payload.habitEntries);
        batch.insertAll(db.routines, payload.routines);
        batch.insertAll(db.routineItems, payload.routineItems);
        batch.insertAll(db.exerciseEntries, payload.exerciseEntries);
        batch.insertAll(db.reminders, payload.reminders);
        batch.insertAll(db.widgetConfigs, payload.widgetConfigs);
      });
    });
  }
}
