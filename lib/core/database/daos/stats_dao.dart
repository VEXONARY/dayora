import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class DailyTaskStats {
  const DailyTaskStats({
    required this.total,
    required this.completed,
    required this.pending,
    required this.discarded,
  });

  final int total;
  final int completed;
  final int pending;
  final int discarded;
}

class DailyHabitStats {
  const DailyHabitStats({
    required this.totalActive,
    required this.completedEntries,
  });

  final int totalActive;
  final int completedEntries;
}

class DailyExerciseStats {
  const DailyExerciseStats({
    required this.entries,
    required this.plannedMinutes,
    required this.actualMinutes,
  });

  final int entries;
  final int plannedMinutes;
  final int actualMinutes;
}

class CategoryTaskCount {
  const CategoryTaskCount({
    required this.categoryId,
    required this.total,
    required this.completed,
  });

  final String? categoryId;
  final int total;
  final int completed;
}

/// Read-only aggregations for separated domain metrics (tasks, habits, exercise).
class StatsDao {
  StatsDao(this.db);

  final AppDatabase db;

  Future<DailyTaskStats> getTaskStatsForDate(String dateKey) async {
    final rows = await db.customSelect(
      '''
      SELECT
        COUNT(*) AS total,
        SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed,
        SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending,
        SUM(CASE WHEN status = 'discarded' THEN 1 ELSE 0 END) AS discarded
      FROM tasks
      WHERE scheduled_date = ?
      ''',
      variables: [Variable.withString(dateKey)],
      readsFrom: {db.tasks},
    ).getSingle();

    return DailyTaskStats(
      total: rows.read<int>('total'),
      completed: rows.readNullable<int>('completed') ?? 0,
      pending: rows.readNullable<int>('pending') ?? 0,
      discarded: rows.readNullable<int>('discarded') ?? 0,
    );
  }

  Future<DailyHabitStats> getHabitStatsForDate(String dateKey) async {
    final activeRow = await db.customSelect(
      '''
      SELECT COUNT(*) AS total_active
      FROM habits
      WHERE status = 'active'
      ''',
      readsFrom: {db.habits},
    ).getSingle();

    final completedRow = await db.customSelect(
      '''
      SELECT COUNT(*) AS completed_entries
      FROM habit_entries
      WHERE date_key = ? AND is_completed = 1
      ''',
      variables: [Variable.withString(dateKey)],
      readsFrom: {db.habitEntries},
    ).getSingle();

    return DailyHabitStats(
      totalActive: activeRow.read<int>('total_active'),
      completedEntries: completedRow.read<int>('completed_entries'),
    );
  }

  Future<DailyExerciseStats> getExerciseStatsForDate(String dateKey) async {
    final row = await db.customSelect(
      '''
      SELECT
        COUNT(*) AS entries,
        COALESCE(SUM(planned_duration_minutes), 0) AS planned_minutes,
        COALESCE(SUM(actual_duration_minutes), 0) AS actual_minutes
      FROM exercise_entries
      WHERE date_key = ?
      ''',
      variables: [Variable.withString(dateKey)],
      readsFrom: {db.exerciseEntries},
    ).getSingle();

    return DailyExerciseStats(
      entries: row.read<int>('entries'),
      plannedMinutes: row.read<int>('planned_minutes'),
      actualMinutes: row.read<int>('actual_minutes'),
    );
  }

  Future<List<CategoryTaskCount>> getTaskCountsByCategoryForDate(
    String dateKey,
  ) async {
    final rows = await db.customSelect(
      '''
      SELECT
        category_id,
        COUNT(*) AS total,
        SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed
      FROM tasks
      WHERE scheduled_date = ?
      GROUP BY category_id
      ORDER BY category_id ASC
      ''',
      variables: [Variable.withString(dateKey)],
      readsFrom: {db.tasks},
    ).get();

    return rows
        .map(
          (row) => CategoryTaskCount(
            categoryId: row.readNullable<String>('category_id'),
            total: row.read<int>('total'),
            completed: row.readNullable<int>('completed') ?? 0,
          ),
        )
        .toList();
  }
}
