import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/database/daos/exercise_dao.dart';
import 'package:dayora/core/database/daos/routines_dao.dart';

void main() {
  late AppDatabase db;
  late RoutinesDao routinesDao;
  late ExerciseDao exerciseDao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    routinesDao = RoutinesDao(db);
    exerciseDao = ExerciseDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  RoutinesCompanion routine({
    required String id,
    required String name,
    String status = 'active',
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return RoutinesCompanion.insert(
      id: id,
      name: name,
      status: Value(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  TasksCompanion task({
    required String id,
    required String title,
    required String dateKey,
    String? sourceRoutineId,
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return TasksCompanion.insert(
      id: id,
      title: title,
      scheduledDate: dateKey,
      sourceRoutineId: Value(sourceRoutineId),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  group('RoutinesDao', () {
    test('watchActiveRoutines returns only active routines', () async {
      await routinesDao.upsertRoutine(routine(id: 'r1', name: 'Morning'));
      await routinesDao.upsertRoutine(
        routine(id: 'r2', name: 'Old', status: 'archived'),
      );
      await routinesDao.upsertRoutine(
        routine(id: 'r3', name: 'Night', createdAt: 2000),
      );

      final rows = await routinesDao.watchActiveRoutines().first;
      expect(rows.map((r) => r.id), ['r1', 'r3']);
    });

    test('watchItemsForRoutine orders items by sortOrder', () async {
      await routinesDao.upsertRoutine(routine(id: 'r1', name: 'Morning'));
      await routinesDao.upsertRoutineItem(
        RoutineItemsCompanion.insert(
          id: 'ri2',
          routineId: 'r1',
          title: 'Stretch',
          sortOrder: const Value(2),
          isExercise: const Value(true),
          plannedDurationMinutes: const Value(10),
        ),
      );
      await routinesDao.upsertRoutineItem(
        RoutineItemsCompanion.insert(
          id: 'ri1',
          routineId: 'r1',
          title: 'Water',
          sortOrder: const Value(1),
        ),
      );

      final items = await routinesDao.watchItemsForRoutine('r1').first;
      expect(items.map((i) => i.id), ['ri1', 'ri2']);
    });

    test('applyRoutineTransaction inserts tasks and exercise entries atomically',
        () async {
      await routinesDao.upsertRoutine(routine(id: 'r1', name: 'Gym'));

      expect(
        await routinesDao.existsRoutineForDate(
          routineId: 'r1',
          dateKey: '2026-12-31',
        ),
        isFalse,
      );

      await routinesDao.applyRoutineTransaction(
        tasks: [
          task(
            id: 't1',
            title: 'Push-ups',
            dateKey: '2026-12-31',
            sourceRoutineId: 'r1',
          ),
          task(
            id: 't2',
            title: 'Shower',
            dateKey: '2026-12-31',
            sourceRoutineId: 'r1',
          ),
        ],
        exerciseEntries: [
          ExerciseEntriesCompanion.insert(
            id: 'ex1',
            taskId: 't1',
            title: 'Push-ups',
            dateKey: '2026-12-31',
            plannedDurationMinutes: const Value(15),
            sets: const Value(3),
            reps: const Value(12),
          ),
        ],
      );

      expect(
        await routinesDao.existsRoutineForDate(
          routineId: 'r1',
          dateKey: '2026-12-31',
        ),
        isTrue,
      );
      expect(
        await routinesDao.existsRoutineForDate(
          routineId: 'r1',
          dateKey: '2026-12-30',
        ),
        isFalse,
      );

      final exercises = await exerciseDao.watchByDate('2026-12-31').first;
      expect(exercises.length, 1);
      expect(exercises.first.taskId, 't1');
    });

    test('applyRoutineTransaction rolls back tasks when exercise FK fails',
        () async {
      await routinesDao.upsertRoutine(routine(id: 'r1', name: 'Gym'));

      await expectLater(
        routinesDao.applyRoutineTransaction(
          tasks: [
            task(
              id: 't1',
              title: 'Squats',
              dateKey: '2026-12-31',
              sourceRoutineId: 'r1',
            ),
          ],
          exerciseEntries: [
            ExerciseEntriesCompanion.insert(
              id: 'ex-bad',
              taskId: 'missing-task',
              title: 'Invalid',
              dateKey: '2026-12-31',
            ),
          ],
        ),
        throwsA(isA<SqliteException>()),
      );

      expect(
        await routinesDao.existsRoutineForDate(
          routineId: 'r1',
          dateKey: '2026-12-31',
        ),
        isFalse,
      );
    });
  });

  group('ExerciseDao', () {
    test('upsertExerciseEntry updates existing record and watchSummaryByRange aggregates',
        () async {
      await db.into(db.tasks).insert(
            task(id: 't1', title: 'Run', dateKey: '2026-12-29'),
          );
      await db.into(db.tasks).insert(
            task(id: 't2', title: 'Lift', dateKey: '2026-12-31'),
          );

      await exerciseDao.upsertExerciseEntry(
        ExerciseEntriesCompanion.insert(
          id: 'ex1',
          taskId: 't1',
          title: 'Run',
          dateKey: '2026-12-29',
          plannedDurationMinutes: const Value(30),
          actualDurationMinutes: const Value(25),
          sets: const Value(1),
          reps: const Value(1),
        ),
      );
      await exerciseDao.upsertExerciseEntry(
        ExerciseEntriesCompanion.insert(
          id: 'ex1',
          taskId: 't1',
          title: 'Run',
          dateKey: '2026-12-29',
          plannedDurationMinutes: const Value(30),
          actualDurationMinutes: const Value(35),
          sets: const Value(1),
          reps: const Value(1),
        ),
      );
      await exerciseDao.upsertExerciseEntry(
        ExerciseEntriesCompanion.insert(
          id: 'ex2',
          taskId: 't2',
          title: 'Lift',
          dateKey: '2026-12-31',
          plannedDurationMinutes: const Value(45),
          actualDurationMinutes: const Value(40),
          sets: const Value(4),
          reps: const Value(10),
        ),
      );

      final summary = await exerciseDao
          .watchSummaryByRange(
            startDateKey: '2026-12-29',
            endDateKey: '2026-12-31',
          )
          .first;

      expect(summary.totalEntries, 2);
      expect(summary.totalPlannedMinutes, 75);
      expect(summary.totalActualMinutes, 75);
      expect(summary.totalSets, 5);
      expect(summary.totalReps, 11);
    });
  });
}
