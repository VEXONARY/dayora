import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/database/daos/backup_dao.dart';
import 'package:dayora/core/database/daos/reminders_dao.dart';
import 'package:dayora/core/database/daos/stats_dao.dart';
import 'package:dayora/core/database/daos/widget_config_dao.dart';

void main() {
  late AppDatabase db;
  late RemindersDao remindersDao;
  late StatsDao statsDao;
  late WidgetConfigDao widgetConfigDao;
  late BackupDao backupDao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    remindersDao = RemindersDao(db);
    statsDao = StatsDao(db);
    widgetConfigDao = WidgetConfigDao(db);
    backupDao = BackupDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('RemindersDao', () {
    test('lists pending scheduled reminders and cancels by target', () async {
      await remindersDao.upsertReminder(
        RemindersCompanion.insert(
          id: 'rem1',
          notificationId: 101,
          targetType: 'task',
          targetId: 't1',
          scheduledEpochMs: 5000,
          timezoneId: 'UTC',
          updatedAt: 1000,
        ),
      );
      await remindersDao.upsertReminder(
        RemindersCompanion.insert(
          id: 'rem2',
          notificationId: 102,
          targetType: 'task',
          targetId: 't1',
          scheduledEpochMs: 2000,
          timezoneId: 'UTC',
          updatedAt: 1000,
        ),
      );

      final pendingAfter3000 =
          await remindersDao.listPendingScheduledAfter(3000);
      expect(pendingAfter3000.map((r) => r.id), ['rem1']);

      final cancelledCount = await remindersDao.cancelByTarget(
        targetType: 'task',
        targetId: 't1',
        updatedAtEpochMs: 6000,
      );
      expect(cancelledCount, 2);

      final remaining = await remindersDao.listPendingScheduledAfter(0);
      expect(remaining, isEmpty);
    });
  });

  group('StatsDao', () {
    test('computes separated task, habit, exercise and category stats', () async {
      await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              id: 'cat-work',
              name: 'Work',
              colorArgb: 0xFF0055FF,
              iconName: 'work',
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't1',
              title: 'Report',
              scheduledDate: '2026-12-31',
              status: const Value('completed'),
              categoryId: const Value('cat-work'),
              createdAt: 1000,
              updatedAt: 2000,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't2',
              title: 'Email',
              scheduledDate: '2026-12-31',
              status: const Value('pending'),
              categoryId: const Value('cat-work'),
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't3',
              title: 'Walk',
              scheduledDate: '2026-12-31',
              status: const Value('discarded'),
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );
      await db.into(db.habits).insert(
            HabitsCompanion.insert(
              id: 'h1',
              name: 'Read',
              frequencyType: 'daily',
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );
      await db.into(db.habitEntries).insert(
            HabitEntriesCompanion.insert(
              id: 'he1',
              habitId: 'h1',
              dateKey: '2026-12-31',
              isCompleted: const Value(true),
              updatedAt: 1000,
            ),
          );
      await db.into(db.exerciseEntries).insert(
            ExerciseEntriesCompanion.insert(
              id: 'ex1',
              taskId: 't1',
              title: 'Stretch',
              dateKey: '2026-12-31',
              plannedDurationMinutes: const Value(15),
              actualDurationMinutes: const Value(20),
            ),
          );

      final taskStats = await statsDao.getTaskStatsForDate('2026-12-31');
      expect(taskStats.total, 3);
      expect(taskStats.completed, 1);
      expect(taskStats.pending, 1);
      expect(taskStats.discarded, 1);

      final habitStats = await statsDao.getHabitStatsForDate('2026-12-31');
      expect(habitStats.totalActive, 1);
      expect(habitStats.completedEntries, 1);

      final exerciseStats = await statsDao.getExerciseStatsForDate('2026-12-31');
      expect(exerciseStats.entries, 1);
      expect(exerciseStats.plannedMinutes, 15);
      expect(exerciseStats.actualMinutes, 20);

      final byCategory =
          await statsDao.getTaskCountsByCategoryForDate('2026-12-31');
      expect(byCategory.length, 2);
      final work = byCategory.firstWhere((c) => c.categoryId == 'cat-work');
      expect(work.total, 2);
      expect(work.completed, 1);
    });
  });

  group('WidgetConfigDao', () {
    test('CRUD and idempotent claimWidgetActionId', () async {
      await widgetConfigDao.upsertConfig(
        WidgetConfigsCompanion.insert(
          instanceId: 'w-1',
          platform: 'android',
          widgetType: 'today_tasks',
          updatedAt: 1000,
        ),
      );

      final loaded = await widgetConfigDao.getByInstanceId('w-1');
      expect(loaded, isNotNull);
      expect(loaded!.widgetType, 'today_tasks');

      final firstClaim = await widgetConfigDao.claimWidgetActionId(
        actionId: 'act-1',
        processedAtEpochMs: 1000,
      );
      final secondClaim = await widgetConfigDao.claimWidgetActionId(
        actionId: 'act-1',
        processedAtEpochMs: 2000,
      );
      expect(firstClaim, isTrue);
      expect(secondClaim, isFalse);

      final deleted = await widgetConfigDao.deleteByInstanceId('w-1');
      expect(deleted, 1);
    });
  });

  group('BackupDao', () {
    test('exportAllData and replaceAllDataInTransaction round-trip', () async {
      await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              id: 'c1',
              name: 'Personal',
              colorArgb: 0xFF22AA55,
              iconName: 'person',
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't1',
              title: 'Original',
              scheduledDate: '2026-12-31',
              categoryId: const Value('c1'),
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );

      final snapshot = await backupDao.exportAllData();
      expect(snapshot.categories.length, 1);
      expect(snapshot.tasks.length, 1);

      // Mutate current DB.
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't2',
              title: 'Extra',
              scheduledDate: '2026-12-31',
              createdAt: 2000,
              updatedAt: 2000,
            ),
          );
      expect((await db.select(db.tasks).get()).length, 2);

      // Restore original snapshot atomically.
      await backupDao.replaceAllDataInTransaction(snapshot);

      final tasks = await db.select(db.tasks).get();
      expect(tasks.length, 1);
      expect(tasks.first.title, 'Original');
    });

    test('replaceAllDataInTransaction rolls back on FK failure preserving state',
        () async {
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't-keep',
              title: 'Keep me',
              scheduledDate: '2026-12-31',
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );

      const brokenPayload = BackupPayload(
        categories: [],
        tasks: [
          TaskRow(
            id: 't-bad',
            title: 'Orphan',
            scheduledDate: '2026-12-31',
            priority: 'medium',
            status: 'pending',
            categoryId: 'missing-category',
            sortOrder: 0,
            createdAt: 1000,
            updatedAt: 1000,
          ),
        ],
        checklistItems: [],
        habits: [],
        habitEntries: [],
        routines: [],
        routineItems: [],
        exerciseEntries: [],
        reminders: [],
        widgetConfigs: [],
      );

      await expectLater(
        backupDao.replaceAllDataInTransaction(brokenPayload),
        throwsA(isA<SqliteException>()),
      );

      final tasks = await db.select(db.tasks).get();
      expect(tasks.length, 1);
      expect(tasks.first.id, 't-keep');
    });
  });
}
