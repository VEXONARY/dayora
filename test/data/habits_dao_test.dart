import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/database/daos/habits_dao.dart';

void main() {
  late AppDatabase db;
  late HabitsDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = HabitsDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  HabitsCompanion habit({
    required String id,
    required String name,
    String status = 'active',
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return HabitsCompanion.insert(
      id: id,
      name: name,
      frequencyType: 'daily',
      frequencyPayload: const Value('{}'),
      targetType: const Value('boolean'),
      targetValue: const Value(1.0),
      status: Value(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  HabitEntriesCompanion entry({
    required String id,
    required String habitId,
    required String dateKey,
    double value = 1.0,
    bool isCompleted = true,
    int updatedAt = 1000,
  }) {
    return HabitEntriesCompanion.insert(
      id: id,
      habitId: habitId,
      dateKey: dateKey,
      value: Value(value),
      isCompleted: Value(isCompleted),
      updatedAt: updatedAt,
    );
  }

  group('HabitsDao', () {
    test('watchActiveHabits returns only active habits', () async {
      await dao.upsertHabit(habit(id: 'h1', name: 'Read', status: 'active'));
      await dao.upsertHabit(habit(id: 'h2', name: 'Run', status: 'paused'));
      await dao.upsertHabit(habit(id: 'h3', name: 'Meditate', status: 'active'));

      final rows = await dao.watchActiveHabits().first;
      expect(rows.map((r) => r.id), ['h1', 'h3']);
    });

    test('upsertHabitEntry enforces one record per habit/day (upsert)', () async {
      await dao.upsertHabit(habit(id: 'h1', name: 'Read'));

      await dao.upsertHabitEntry(
        entry(id: 'e1', habitId: 'h1', dateKey: '2026-12-31', value: 0, isCompleted: false, updatedAt: 1000),
      );
      await dao.upsertHabitEntry(
        entry(id: 'e1b', habitId: 'h1', dateKey: '2026-12-31', value: 1, isCompleted: true, updatedAt: 2000),
      );

      final sameDay = await dao.getEntryForDay(habitId: 'h1', dateKey: '2026-12-31');
      expect(sameDay, isNotNull);
      expect(sameDay!.value, 1.0);
      expect(sameDay.isCompleted, isTrue);
      expect(sameDay.updatedAt, 2000);

      // Only one row for that habit+day.
      final allForDay = await dao.watchEntriesForDate('2026-12-31').first;
      expect(allForDay.where((e) => e.habitId == 'h1').length, 1);
    });

    test('upsertHabitEntry keeps different days as separate rows', () async {
      await dao.upsertHabit(habit(id: 'h1', name: 'Read'));

      await dao.upsertHabitEntry(entry(id: 'e1', habitId: 'h1', dateKey: '2026-12-30'));
      await dao.upsertHabitEntry(entry(id: 'e2', habitId: 'h1', dateKey: '2026-12-31'));

      final history = await dao.watchHistory('h1').first;
      expect(history.map((e) => e.dateKey), ['2026-12-31', '2026-12-30']);
    });

    test('getEntryForDay returns null when missing', () async {
      await dao.upsertHabit(habit(id: 'h1', name: 'Read'));
      final result = await dao.getEntryForDay(habitId: 'h1', dateKey: '2026-12-31');
      expect(result, isNull);
    });
  });
}
